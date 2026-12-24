#!/bin/bash
# Mapeamento nativo hidutil para TGT Target Sherman 60% ABNT2 (USB 0603:9800)
# Troca Left Control (0x7000000E0) <-> Left Command/Win (0x7000000E3)
# Para reverter: hidutil property --matching '{"VendorID":0x0603,"ProductID":0x9800}' --set '{"UserKeyMapping":[]}'
hidutil property --matching '{"VendorID":0x0603,"ProductID":0x9800}' --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x7000000E0,"HIDKeyboardModifierMappingDst":0x7000000E3},
  {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E0}
]}' >/dev/null
