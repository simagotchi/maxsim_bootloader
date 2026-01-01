#!/bin/sh
make simagotchi_defconfig
./make.sh --spl-new CROSS_COMPILE=arm-linux-gnueabihf-
./make.sh itb /src/rkbin/RKTRUST/RV1106TOS.ini
./make.sh --spl /src/rkbin/RKBOOT/RV1106MINIALL.ini
