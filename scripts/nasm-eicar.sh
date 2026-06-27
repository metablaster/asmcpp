#!/usr/bin/bash

Assembler=$1
ProjectDir=$2
Configuration=$3
Platform=$4
VariantFlags=$5
PlatformFlags=$6
Intermediate=$ProjectDir/intermediate/$Configuration$Platform

echo "Assembling: constants.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/constants.o -l $Intermediate/constants.lst $ProjectDir/source/constants.asm
echo "Assembling: eicar.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/eicar.o -l $Intermediate/eicar.lst $ProjectDir/source/eicar.asm
