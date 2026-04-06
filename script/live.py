#!/usr/bin/env python3

# Copyright (c) 2025, Advanced Micro Devices Inc.

import spidev
import time

# ---------- Config ----------
SPI_BUS = 0
SPI_DEV = 0              # CE0=0, CE1=1
SPI_MODE = 0            # try 0/1/2/3 if needed
SPI_SPEED_HZ = 500_000
BITS_PER_WORD = 8

NUM_READS = 256
T_CSH_BETWEEN_READS_S = 0.0003   # CS HIGH time between reads
PRE_XFER_DELAY_S  = 0.0001       # optional guard before each transfer
POST_XFER_DELAY_S = 0.00005      # optional guard after each transfer

PLOT_SKIP = 30                   # ignore first N samples in the plots (not in prints)

# Live-plot tuning
REFRESH_EVERY = 1               # update plots every N samples (1 = every sample)
GUI_PAUSE_S    = 0.001          # small pause so GUI can refresh

# Optional: set your effective sampling rate (reads per second) so FFT x-axis is in MHz.
SAMPLE_RATE_HZ = 40000000    # e.g., 500.0
# ---------------------------

# --- WRITE sequences (as provided) ---
write_cmd_rst_axis   = [0x09, 0x44, 0xa0, 0x00, 0x28, 0x01, 0x00, 0x00, 0x00, 0xa5]
write_cmd_rst_rdfifo = [0x09, 0x44, 0xA0, 0x00, 0x18, 0x01, 0x00, 0x00, 0x00, 0xa5]

# --- READ (cmd+dummy in ONE transfer so CS stays LOW throughout) ---
read_cmd  = [
    0x05,
    0x44, 0xA0, 0x00, 0x20,  # change to 0x18 here if you want to read that address
    0x01,
    0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00
]

def rev8(x: int) -> int:
    x = ((x & 0xF0) >> 4) | ((x & 0x0F) << 4)
    x = ((x & 0xCC) >> 2) | ((x & 0x33) << 2)
    x = ((x & 0xAA) >> 1) | ((x & 0x55) << 1)
    return x & 0xFF

# LSB-first on the wire
write_cmd_rst_axis_lsb   = [rev8(b) for b in write_cmd_rst_axis]
write_cmd_rst_rdfifo_lsb = [rev8(b) for b in write_cmd_rst_rdfifo]
read_cmd_lsb_master      = [rev8(b) for b in read_cmd]   # do not mutate

def configure_spi(spi: spidev.SpiDev):
    spi.mode = SPI_MODE
    spi.max_speed_hz = SPI_SPEED_HZ
    spi.bits_per_word = BITS_PER_WORD
    spi.cshigh = False
    if hasattr(spi, "no_cs"): spi.no_cs = False
    if hasattr(spi, "threewire"): spi.threewire = False
    if hasattr(spi, "loop"): spi.loop = False

def read_once(spi) -> int:
    """Return the 32-bit payload decoded from the last 4 RX bytes (MSB..LSB)."""
    tx = read_cmd_lsb_master[:]   # fresh copy
    if PRE_XFER_DELAY_S > 0: time.sleep(PRE_XFER_DELAY_S)
    raw = spi.xfer2(tx, SPI_SPEED_HZ, 0, BITS_PER_WORD)
    if POST_XFER_DELAY_S > 0: time.sleep(POST_XFER_DELAY_S)
    resp = [rev8(b) for b in raw]
    b3, b2, b1, b0 = resp[-4:]  # MSB..LSB
    return (b3 << 24) | (b2 << 16) | (b1 << 8) | b0

def sign_extend_14(u14: int) -> int:
    """Two's complement to signed int for 14-bit values."""
    u14 &= 0x3FFF
    return u14 - 0x4000 if (u14 & 0x2000) else u14

def main():
    # Lazy-import plotting libs so script still runs headless
    try:
        import numpy as np
        import matplotlib.pyplot as plt
        HAVE_PLOT = True
    except Exception:
        HAVE_PLOT = False

    spi = spidev.SpiDev()
    try:
        spi.open(SPI_BUS, SPI_DEV)
        configure_spi(spi)

        # Optional initial writes
        spi.xfer2(write_cmd_rst_axis_lsb[:], SPI_SPEED_HZ, 0, BITS_PER_WORD)
        time.sleep(0.001)
        spi.xfer2(write_cmd_rst_rdfifo_lsb[:], SPI_SPEED_HZ, 0, BITS_PER_WORD)
        time.sleep(0.001)

        vals_signed = []  # signed 14-bit results

        # ----------- Live plot setup -----------
        if HAVE_PLOT:
            plt.ion()

            # Time-domain figure
            fig_time = plt.figure()
            ax_time = fig_time.add_subplot(111)
            line_time, = ax_time.plot([], [], marker='o', linewidth=1)
            ax_time.set_title(f"SPI Read (upper 14-bit signed) — live, skip first {PLOT_SKIP}")
            ax_time.set_xlabel("Sample index")
            ax_time.set_ylabel("Upper 14-bit value (signed)")
            ax_time.grid(True)

            # FFT figure
            fig_fft = plt.figure()
            ax_fft = fig_fft.add_subplot(111)
            line_fft, = ax_fft.plot([], [])
            if SAMPLE_RATE_HZ and SAMPLE_RATE_HZ > 0:
                ax_fft.set_xlabel("Frequency (MHz)")
            else:
                ax_fft.set_xlabel("FFT bin (set SAMPLE_RATE_HZ for MHz)")
            ax_fft.set_ylabel("Magnitude")
            ax_fft.set_title("FFT of upper 14-bit data (live)")
            ax_fft.grid(True)

        # ----------- Acquisition loop -----------
        for i in range(NUM_READS):
            v32 = read_once(spi)

            # Extract UPPER 14 bits (bits 31..18), two's complement
            upper14_u = (v32 >> 18) & 0x3FFF
            upper14_s = sign_extend_14(upper14_u)
            vals_signed.append(upper14_s)

            # Print each result
            print(f"[{i:03d}] value32=0x{v32:08X}  upper14_u=0x{upper14_u:04X}  upper14_s={upper14_s}")

            # Live update plots
            if HAVE_PLOT and (i + 1) % REFRESH_EVERY == 0:
                plot_vals = vals_signed[PLOT_SKIP:]
                if plot_vals:
                    # ---- Time domain ----
                    x = list(range(PLOT_SKIP, PLOT_SKIP + len(plot_vals)))
                    line_time.set_data(x, plot_vals)
                    ax_time.relim()
                    ax_time.autoscale_view()

                    # ---- FFT ----
                    y = np.array(plot_vals, dtype=float)
                    y = y - np.mean(y)  # remove DC
                    N = len(y)
                    if N >= 2:
                        window = np.hanning(N)
                        yw = y * window
                        Y = np.fft.rfft(yw)
                        mag = np.abs(Y)

                        if SAMPLE_RATE_HZ and SAMPLE_RATE_HZ > 0:
                            freqs_hz = np.fft.rfftfreq(N, d=1.0 / SAMPLE_RATE_HZ)
                            freqs_mhz = freqs_hz / 1e6
                            line_fft.set_data(freqs_mhz, mag)
                            ax_fft.set_xlim(0, np.max(freqs_mhz) if freqs_mhz.size else 1)
                        else:
                            bins = np.arange(len(mag))
                            line_fft.set_data(bins, mag)
                            ax_fft.set_xlim(0, len(mag) - 1 if len(mag) else 1)

                        ax_fft.relim()
                        ax_fft.autoscale_view()

                    # Draw/flush
                    fig_time.canvas.draw_idle()
                    fig_fft.canvas.draw_idle()
                    fig_time.canvas.flush_events()
                    fig_fft.canvas.flush_events()
                    if GUI_PAUSE_S > 0:
                        plt.pause(GUI_PAUSE_S)

            if T_CSH_BETWEEN_READS_S > 0:
                time.sleep(T_CSH_BETWEEN_READS_S)

        # Keep windows open at the end
        if HAVE_PLOT:
            plt.ioff()
            plt.show()
        else:
            print("Live plots disabled (numpy/matplotlib not available). Tip: pip install numpy matplotlib")

    except Exception as e:
        print("SPI error:", e)
    finally:
        spi.close()

if __name__ == "__main__":
    main()
