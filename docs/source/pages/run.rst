.. _run:

.. Copyright (c) 2025-2026, Advanced Micro Devices Inc.

   Permission is hereby granted, free of charge, to any person obtaining a copy
   of this software and associated documentation files (the "Software"), to deal
   in the Software without restriction, including without limitation the rights
   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
   copies of the Software, and to permit persons to whom the Software is
   furnished to do so, subject to the following conditions:

   The above copyright notice and this permission notice shall be included in
   all copies or substantial portions of the Software.

   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
   THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
   THE SOFTWARE.



Run Images on Target
====================

.. _Prerequisites:

Prerequisites
-------------

* Vivado Lab Edition 2025.2 - sufficient for the run/program flow (Hardware Manager only; the full Vivado Design Suite is not required)

* SCU35 Evaluation board

* Digilent Zmod Scope 1410: 2-channel 14-bit Oscilloscope Module https://digilent.com/shop/zmod-scope-1410-2-channel-14-bit-oscilloscope-module/

* The prebuilt binary files must already be downloaded - required to execute the programming steps below

Programming the QSPI
--------------------

With the SCU35 powered on and USB JTAG connected to the development machine.

* Open the hardware manager under Program and Debug in the Flow Navigator

* Select Open Target and Auto Connect

.. figure:: images/run/2.png
  :width: 50%
  :align: center
  :alt: flasher

* Select Add Configuration Memory Device 

.. figure:: images/run/3.png
  :width: 50%
  :align: center
  :alt: flasher

* Select 128 Mb QSPI 

.. figure:: images/run/4.png
  :width: 50%
  :align: center
  :alt: flasher

* Select yes for the programming the memory now  

.. figure:: images/run/5.png
  :width: 50%
  :align: center
  :alt: flasher

* Select the PDI and click Apply then OK 

.. figure:: images/run/6.png
  :width: 50%
  :align: center
  :alt: flasher  


* Wait for the device to be programmed 

.. figure:: images/run/7.png
  :width: 50%
  :align: center
  :alt: flasher  


Board Setup
-----------

The following figure shows how to set up the SCU35

Ensure the HSIO ADC card is fitted to the HSIO Port  

.. figure:: images/run/setup.jpg
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup


**Board jumper and switch settings**

This is a onetime setup and the board should have been delivered to you with
these default settings, but it is good to double check for the first time when
you get the board.

* Make sure the J35 jumper is set to QSPI boot, on pins 1 and 2.

.. figure:: images/run/jumper.png
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

**SPI Settings**

The SPI interface from the external micro controller connects to the SPI pins on the RASP HAT header 1 (see the pin table below) 

**Communicating with the SCU35 Board over SPI**

The application works by turning a sequence of SPI bytes into AXI Lite transaction. Throughout this 
transaction the SCU35 is SPI Slave. 

AXI Commands are sent in the following format. 


AXI 4 Lite Read

+----------------------+--------------------------------------------------------------------+
|  Command             |   Function with respect to TRD use cases                           |
+======================+====================================================================+
|  0x05                |   command to read over AXI Interface                               |
+----------------------+--------------------------------------------------------------------+
|  Addr MSB            |   Most Significant Byte of AXI Address                             |
+----------------------+--------------------------------------------------------------------+
|  Addr                |   Address Byte                                                     |
+----------------------+--------------------------------------------------------------------+
|  Addr                |   Address Byte                                                     |
+----------------------+--------------------------------------------------------------------+
|  Addr LSB            |   Least Significant Byte of AXI Address                            |
+----------------------+--------------------------------------------------------------------+
|  Length              |   Always 1 for AXI Lite                                            |
+----------------------+--------------------------------------------------------------------+
|  Dummy               |   Number of Dummy Bytes to complete transaction                    |
+----------------------+--------------------------------------------------------------------+

AXI Lite Write

+----------------------+--------------------------------------------------------------------+
|  Command             |   Function with respect to TRD use cases                           |
+======================+====================================================================+
|  0x09                |   command to Write over AXI Interface                              |
+----------------------+--------------------------------------------------------------------+
|  Addr MSB            |   Most Significant Byte of AXI Address                             |
+----------------------+--------------------------------------------------------------------+
|  Addr                |   Address Byte                                                     |
+----------------------+--------------------------------------------------------------------+
|  Addr                |   Address Byte                                                     |
+----------------------+--------------------------------------------------------------------+
|  Addr LSB            |   Least Significant Byte of AXI Address                            |
+----------------------+--------------------------------------------------------------------+
|  Length              |   Always 1 for AXI Lite                                            |
+----------------------+--------------------------------------------------------------------+
|  Data Words          |   Data to be written must 32 bits                                  |
+----------------------+--------------------------------------------------------------------+


**Connection to the RPI**

To connect the RPI to the SCU35 we will use the 40 Pin connector on the RPI and the RASP HAT header 1
on the SCU35. 

The overall connections should look as below 

.. figure:: images/run/overall.jpg
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

From the RPI we are going to use SPI0 and CS0 the pins are 

+----------------------+-------------------+---------+----------+
|  Function            |  SCU35 RASP HAT1  |   RPI   |  Color   |
+======================+===================+=========+==========+
|  MOSI                |  21               |   19    | Yellow   |
+----------------------+-------------------+---------+----------+
|  MISO                |  19               |   21    | Green    |
+----------------------+-------------------+---------+----------+
|  SCLK                |  23               |   23    | Orange   | 
+----------------------+-------------------+---------+----------+
|  CS                  |  24               |   24    | Red      |
+----------------------+-------------------+---------+----------+
|  GND                 |  39               |   39    | Black    |
+----------------------+-------------------+---------+----------+



This should look as in the diagrams below 

.. figure:: images/run/rpi_wire_1.jpg
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

.. figure:: images/run/rpi_wire_2.jpg
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

**Setting up the RPI**

As we need to use the SPI on the RPI Hat header to connect to the SCU35 Board.

The first stage is to install the spi dev libraries which can be installed using the command::

  pip install spidev

The next stage is to enable the SPI port within the RPI  

.. figure:: images/run/rpi_config.PNG
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

After doing this the RPI will need to be re booted. 

**Communicating between the RPI and SCU35**

There is a sample script (access.py) provided under the script folder.
This script reads samples from the ADC and plots the output as shown below.

Addresses used in the system are.

* BRAM Scratch pad area 0xC000_0000
* AXI Stream Fifo 0x44A0_0000 
* AXI GPIO to reset FIFO 0x4000_0000 - set lsb to 0 to reset the FIFO 

Note the FIFO data content is accessed via the register address 0x44A0_0020 this reads out the data from the FIFO as received 
from the Zmod Scope. 

Along with forming the packets this script also converts the packet data into the LSB format which the SPI IP Core expects. 

Using a signal source into the Zmod scope such as an Analog Discovery will enable the signal to be captured. 

.. figure:: images/run/capture.png
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

Another script FFT.py will run a FFT on the captured data and plot the results. 

.. figure:: images/run/fft.png
  :width: 50%
  :align: center
  :alt: SCU35 Board Setup

While the final script live.py will run a live capture and plot of the data and FFT.

**Data Output**
The script provided will read out the FIFO a number of sample from the ADC and demonstrates how to synchronize the samples.

Data is read from the address 0x44A0_0020 which is the FIFO data register, prior to reading the data samples the FIFO is Reset
This reset ensure the data is read from the start of the stream 

Of the 32 bits read the upper 16 relate to channel 1 and the lower relate to channel 2. Note only 14 bits are used a such the lower 
2 bits can be ignored. The data is also represented as a 2's compliment number which must be take into account plotting. 

Read sequence

1. send in command to reset the RD FIFO at address 0x44A0_0018 with data 0xa5
2. send in command to reset the AXIS Stream at address 0x44A0_0028 with data 0xa5
3. send in command to read the FIFO data register at address 0x44A0_0020 - This is read a number of times as per the read Length

For information on the AXI Stream FIFO refer to the following link

https://docs.amd.com/r/en-US/pg080-axi-fifo-mm-s/Register-Space

**Internal Observation**

The design includes several ILA which can be accessed over the JTAG connection. The ILA is connected to the SPI I/O, Status of the 
Zmod IP core and the AXI networks within the FPGA, the AXI Stream output from the Zmod is also captured. A standard ILA also provides
coverage of the reset of the AXI Fifo. 

These ILAs are provided to help you further understand the design if desired. 
