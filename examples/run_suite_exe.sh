#!/bin/bash
#------------------------------------------------
# The Virtual Monte Carlo examples
# Copyright (C) 2014 Ivana Hrivnacova
# All rights reserved.
#
# For the licensing terms see geant4_vmc/LICENSE.
# Contact: root-vmc@cern.ch
#-------------------------------------------------

#
# Run tests for all VMC examples from built executables.
# Only g4tgeoConfig.C and g3tgeoConfig.C configurations are tested.
# The executables are supposed to be on the executable path.
#
# Usage:
# run_suite_exe.sh [--g3=on|off] [--g4=on|off] [--garfield=on|off] [--examples="E01 E03 ..."]
#
# By I. Hrivnacova, IPN Orsay

# Disable both native and web ROOT graphics for executable tests.
# ROOT_BATCH alone does not disable the web geometry viewer.
export ROOT_BATCH=1
export ROOT_WEBDISPLAY=off

CURDIR=`pwd`
OUTDIR=$CURDIR/logs/run_exe
PASSED="0"
FAILED="0"

# Set 1 to 0 if you want to skip given MC or Garfield test
TESTG3="1"
TESTG4="1"
TESTMULTI="1"

# When running on Mac with SIP enabled, the DYLD_LIBRARY_PATH must be defined
# via another env variable
RUN_ENV=""
if [[ ${ROOT_LD_LIBRARY_PATH} ]]
then
  RUN_ENV="env DYLD_LIBRARY_PATH=${ROOT_LD_LIBRARY_PATH} "
fi

# Run Garfield optionally
TESTGARFIELD="1"

# The default list of examples (all)
ALL_EXAMPLES="E01 E02 E03 E06 A01 ExGarfield Gflash Monopole TR"
EXAMPLES="$ALL_EXAMPLES"

# Function arguments:
# {1}  Run macro:  g3[q,b], g4[a,b]
function run_mc_exe()
{
  echo "... Running ${1}vmc_example$EXAMPLE"
  $RUN_ENV ${1}vmc_example$EXAMPLE >& $OUT/${1}vmc_example$EXAMPLE.out
  evaluate_run "$?"
}

# Function arguments:
# {1}  Run macro:  g3[q,b], g4[a,b]
function run_mc_exe_option()
{
  echo "... Running ${1}vmc_example$EXAMPLE${2}"
  $RUN_ENV ${1}vmc_example$EXAMPLE${2} >& $OUT/${1}vmc_example$EXAMPLE${2}.out
  evaluate_run "$?"
}

function evaluate_run()
{
  if [ "$1" -eq "0" ]; then
    PASSED=$((PASSED + 1))
    echo " ... passed"
  else
    FAILED=$((FAILED + 1))
    echo " ... failed (exit status $1)"
  fi
}

# Process script arguments
for arg in "${@}"
do
  #echo "got: $arg"
  case $arg in
    "--g3=on"        ) TESTG3="1" ;;
    "--g3=off"       ) TESTG3="0" ;;
    "--g4=on"        ) TESTG4="1" ;;
    "--g4=off"       ) TESTG4="0" ;;
    "--multi=on"     ) TESTMULTI="1" ;;
    "--multi=off"    ) TESTMULTI="0" ;;
    "--garfield=on"  ) TESTGARFIELD="1" ;;
    "--garfield=off" ) TESTGARFIELD="0" ;;
     --examples=*    ) EXAMPLES=${arg#--examples=} ;;
    *                ) echo "Unsupported option $arg chosen."
                       echo "run_suite_exe.sh [--g3=on|off] [--g4=on|off] [--garfield=on|off] [--examples=\"E01 E03 ...\"]"
                       exit 1
                       ;;
  esac
done

# Recreate log directory only if running test for both G3 and G4
if [ "$TESTG3" = "1" -a  "$TESTG4" = "1"  -a "$EXAMPLES" = "$ALL_EXAMPLES" ]; then
  rm -fr $OUTDIR
fi

for EXAMPLE in $EXAMPLES
do
  OUT=$OUTDIR/$EXAMPLE
  if [ ! -d $OUT ]; then
    mkdir -p $OUT
  fi

  # skip Garfield if switch off
  if [ "$EXAMPLE" = "ExGarfield" -a "$TESTGARFIELD" = "0" ]; then
    continue 1
  fi

  cd $CURDIR/$EXAMPLE

  if [ "$TESTG3" = "1" -a "$EXAMPLE" != "Monopole" ]; then
    if [ "$EXAMPLE" = "E03" ]; then
      run_mc_exe_option g3 a
      run_mc_exe_option g3 b
      run_mc_exe_option g3 c
      run_mc_exe_option g3 d
    else
      run_mc_exe g3
    fi
  fi

  if [ "$TESTG4" = "1" ]; then
    if [ "$EXAMPLE" = "E03" ]; then
      run_mc_exe_option g4 a
      run_mc_exe_option g4 b
      run_mc_exe_option g4 c
      run_mc_exe_option g4 d
    else
      run_mc_exe g4
    fi
  fi
  if [ "$TESTMULTI" = "1" ]; then
    if [ "$EXAMPLE" = "E03" ]; then
      run_mc_exe_option multi c
    fi
  fi
  echo " "

  # clean-up generated files
  rm -f Example*.root
  rm -f gphysi.dat
done

cd $CURDIR

echo "Run summary: $PASSED passed, $FAILED failed."
exit "$FAILED"
