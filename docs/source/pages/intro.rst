.. _intro:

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


Introduction
============

The SCU35 Data Acquisition Design demonstrates how to expand the IO of your system to function
with a high performance interface. 

Features:
*********

* Vivado standalone design which enables SPI interface to AXI and AXI Lite network within the FPGA. 

* Supports platforms:

  * SCU35 Evaluation Board https://www.amd.com/en/products/adaptive-socs-and-fpgas/evaluation-boards/scu35.html

  * Digilent Zmod Scope 1410: 2-channel 14-bit Oscilloscope Module https://digilent.com/shop/zmod-scope-1410-2-channel-14-bit-oscilloscope-module/ 


Hardware Design
***************

This base design is a Vivado design which enables the SPI transactions using a specific protocol to access the AXI network.
Connected to the AXI network is an AXI BRAM to act as a scratch pad area and a AXI Stream FIFO which stores the output data
from the ADC used in the example. 


.. figure:: images/intro/1.PNG
    :width: 75%
    :align: center
    :alt: System Design Block Diagram


Software Stack
**************
* No embedded software is used in this appication.

Package
*******

The reference design package contains of 2 parts:

* Binaries

  * Pre-built binary - This is a BIN file which can be programmed into the QSPI memory.


* Sources

  * Sources and build scripts to build hardware, software and documentation.

  * Available in the https://github.com/Xilinx/scu35-data-acquisition-design/tree/v2025.2 repository


Binaries
--------
The SCU35 Data Acquisition Design provides a precompiled binary.

It has the following contents:

* PDI file for QSPI programming

Sources
-------

Sources for the design are available in the git repository.
It provides:

* Sources for the hardware design

* Sources for the documentation

* Makefiles and Scripts to build all the sources

Clone the git repository for the current release tag.
::

  # Create and move to directory where the source repository is to be cloned
  mkdir -p <target directory>
  cd <target directory>

  # clone and switch to current release tag v2025.2)
  git clone https://github.com/Xilinx/scu35-data-acquisition-design.git
  cd scu35-data-acquisition-design
  git checkout v2025.2

From the cloned area, run :code:`make help` to see various build options.

The repository directory structure is as follow::

 scu35-data-acquisition-design
 ├── docs
 │   ├── ... document sources
 │   └── Makefile           # Documentation Makefile
 ├── hw
 │   ├── ip_repo
 │   ├── Makefile           # Hardware Makefile
 │   └── scu35_prod_base    # sources for each variant
 ├── LICENSE
 ├── Makefile               # Top level Makefile
 ├── README.md
 ├── prebuilt               # QSPI programming file
 └── script




Licenses
********

The design includes files licensed by AMD and third parties under the terms
of the GNU General Public License, GNU Lesser General Public License,
BSD License, MIT License, and other licenses.

You are solely responsible for checking any files you
use for notices and licenses and for complying with any terms applicable to your
use of the design any third party files supplied with the design.


