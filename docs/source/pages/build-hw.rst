.. _build_hw:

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


Build the Vivado Design
=======================

Prerequisites
-------------

* Vivado Design Suite 2025.2

* SCU35 Evaluation board

* Digilent Zmod Scope 1410: 2-channel 14-bit Oscilloscope Module https://digilent.com/shop/zmod-scope-1410-2-channel-14-bit-oscilloscope-module/ 

Build Flow Tutorial for SCU35 Data Acquisition Design
-----------------------------------------------------

Clone Sources Repository
************************

Skip the following steps if the Git repository has already been downloaded and extracted to a working directory.

Clone the Git Repository for the current release tag.
::

	# Create and move to directory where the source repository is to be cloned
	mkdir -p <target directory>
	cd <target directory>

	# clone git repo and switch to the current release tag (v2025.2)
	git clone https://github.com/Xilinx/scu35-data-acquisition-design.git
	cd scu35-data-acquisition-design
	git checkout v2025.2
	export REPO_SRC=<target directory>/scu35-data-acquisition-design

.. note:: refer REPO_SRC=<target directory>/scu35-data-acquisition-design for rest of the documentation

$REPO_SRC/hw directory provides sources to build the following components:

* Vivado project
* Hardware PDI


Batch Vivado Build Using Make Option
************************************

On Linux, set up the Vivado environment in a terminal window by sourcing <Vivado_install_path>/settings64.sh.

To build the Vivado project using the provided Makefile, type the following in the $REPO_SRC directory::

	make build_hw 

The result of this operation will be an PDI file in *output/scu35-prod-base/reference_images/data_acquisition_wrapper.pdi.*

To see more Makefile options::

	make help


Using Vivado to Generate Device Image
*************************************

To run the Vivado portion manually, follow the instructions in this section.

#. Copy the hardware sources to a filesystem with > 15GB space, called $EXP_WS in this document.  Create a subdirectory for the hardware under $EXP_WS, called hw_ws.  Copy the sources to this directory (fill in board and silicon type)::

        mkdir -p $EXP_WS/hw_ws
	cp -r $REPO_SRC/hw/scu35_prod_base $EXP_WS/hw_ws
	cp -r $REPO_SRC/hw/ip_repo         $EXP_WS/hw_ws

#. Open the Vivado GUI.

   Set up the Vivado environment in a terminal window by sourcing
   <Vivado_install_path>/settings64.sh, then at the command prompt enter
   (fill in board and silicon type)::

     cd $EXP_WS/hw_ws/scu35_prod_base
     vivado -source ./scripts/build_proj.tcl

   A Vivado GUI as shown below will open with project populated.

   .. figure:: images/base_vivado/base.PNG
     :width: 100%
     :align: center
     :alt: Vivado GUI

#. Look at the block design.

   In the Flow Navigator pane on the left-hand side under IP Integrator, click
   on *Open Block Design*. An IP Integrator (IPI) block design
   (*data_acquisition.bd*) becomes visible.

   .. figure:: images/base_vivado/1.PNG
     :width: 100%
     :align: center
     :alt: IPI Block Design


#. *At this point you can opt for 2 options to Write Device Image*.

Option 1 (Recommended): Run the implementation script.

#. To automatically run Vivado all the way through to Write Device Image, type the following in the Tcl Console window,
   then skip to the next section::

	source ./scripts/run_impl.tcl

   When the script finishes, the file *data_acquisition_wrapper.pdi* will be available in *$EXP_WS/hw_ws/scu35_prod_base/vivado/data_acquisition.runs/impl_1*

Option 2 (Alternatively): Run the steps in the ``run_impl.tcl`` individually as below.

#. Implement the design.

   Click on *Generate Device Image* in the Flow Navigator pane on the left-hand side under Program and Debug. Leave default settings and click OK.

   .. figure:: images/base_vivado/generate_device_image_dialog.PNG
     :width: 100%
     :align: center
     :alt: Generate Device Image dialog

   When the process finishes, a dialog box will open, offering choices of what to do next.  Hit Cancel. The device image (PDI) for the design will be generated and available at *$EXP_WS/hw_ws/scu35_prod_base/vivado/data_acquisition.runs/impl_1/data_acquisition_wrapper.pdi*.

