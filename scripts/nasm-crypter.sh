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
echo "Assembling: file.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/file.o -l $Intermediate/file.lst $ProjectDir/source/file.asm
echo "Assembling: aes.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/aes.o -l $Intermediate/aes.lst $ProjectDir/source/aes.asm
echo "Assembling: encryption.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/encryption.o -l $Intermediate/encryption.lst $ProjectDir/source/encryption.asm
echo "Assembling: crypter.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/crypter.o -l $Intermediate/crypter.lst $ProjectDir/source/crypter.asm
echo "Assembling: main.asm"
"$Assembler" $VariantFlags $PlatformFlags -o $Intermediate/main.o -l $Intermediate/main.lst $ProjectDir/source/main.asm
