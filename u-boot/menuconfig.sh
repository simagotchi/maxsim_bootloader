#!/bin/sh
make simagotchi_defconfig
make menuconfig

cp .config configs/simagotchi_defconfig
