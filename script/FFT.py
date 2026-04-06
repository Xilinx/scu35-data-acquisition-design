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

PLOT_SKIP = 30                   # ignore first N samples when plotting & FFT
# Set this to your effective loop sampling rate (reads per second) to label FFT in MHz
SAMPLE_RATE_HZ = 40000000     # e.g., 500.0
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

        for i in range(NUM_READS):
            v32 = read_once(spi)

            # Extract UPPER 14 bits (bits 31..18), then convert from two's complement
            upper14_u = (v32 >> 18) & 0x3FFF
            upper14_s = sign_extend_14(upper14_u)
            vals_signed.append(upper14_s)

            print(f"[{i:03d}] value32=0x{v32:08X}  upper14_u=0x{upper14_u:04X}  upper14_s={upper14_s}")

            if T_CSH_BETWEEN_READS_S > 0:
                time.sleep(T_CSH_BETWEEN_READS_S)

        # -------------------- Plot & FFT (skip first PLOT_SKIP samples) --------------------
        try:
            import numpy as np
            import matplotlib.pyplot as plt

            plot_vals = vals_signed[PLOT_SKIP:]
            if not plot_vals:
                print(f"Nothing to plot/FFT: collected {len(vals_signed)} samples; PLOT_SKIP={PLOT_SKIP}.")
                return

            # Time-domain plot
            x = list(range(PLOT_SKIP, PLOT_SKIP + len(plot_vals)))
            plt.figure()
            plt.plot(x, plot_vals, marker='o', linewidth=1)
            plt.title(f"SPI Read (upper 14 bits signed) — samples {PLOT_SKIP}..{NUM_READS-1}")
            plt.xlabel("Sample index")
            plt.ylabel("Upper 14-bit value (signed)")
            plt.grid(True)
            plt.tight_layout()

            # FFT: remove DC, window, rFFT
            y = np.array(plot_vals, dtype=float)
            y = y - np.mean(y)
            N = len(y)
            window = np.hanning(N)
            yw = y * window
            Y = np.fft.rfft(yw)
            mag = np.abs(Y)

            if SAMPLE_RATE_HZ and SAMPLE_RATE_HZ > 0:
                freqs_hz = np.fft.rfftfreq(N, d=1.0 / SAMPLE_RATE_HZ)
                freqs_mhz = freqs_hz / 1e6       # <<< plot in MHz
                x_label = "Frequency (MHz)"
                x_axis = freqs_mhz
            else:
                # If sample rate unknown, still plot bins; label accordingly
                x_axis = np.arange(len(mag))
                x_label = "FFT bin (set SAMPLE_RATE_HZ for MHz)"

            plt.figure()
            plt.plot(x_axis, mag)
            plt.title(f"FFT of upper 14-bit data (N={N}, skip={PLOT_SKIP})")
            plt.xlabel(x_label)
            plt.ylabel("Magnitude")
            plt.grid(True)
            plt.tight_layout()

            plt.show()

        except Exception as e:
            print("Plot/FFT skipped (missing numpy/matplotlib or display error):", e)
            print("Tip: pip install numpy matplotlib")

    except Exception as e:
        print("SPI error:", e)
    finally:
        spi.close()

if __name__ == "__main__":
    main()
