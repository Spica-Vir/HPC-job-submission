#!/bin/bash

#---- BEGIN_USER ----# A reminder of providing version & other information to version_control.txt file. All 'CRYSTAL17' should be substituted
function welcome_msg {
    core_version=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,22,11))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_date=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,33,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_author=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,54,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_contact=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,75,31))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_acknolg=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,106,length($0)))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_version=$(grep 'CRYSTAL23' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,22,11))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_date=$(grep 'CRYSTAL23' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,33,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_author=$(grep 'CRYSTAL23' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,54,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_contact=$(grep 'CRYSTAL23' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,75,31))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_acknolg=$(grep 'CRYSTAL23' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,106,length($0)))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    cat << EOF
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
    _   _   _   _______   _          ___        ___       _______    _______   
   | | | | | | |  _____| | |       / ___ \    / ___ \    / _   _ \  |  _____|  
   | | | | | | | |       | |      / /   \_\  / /   \ \  | / \ / \ | | |        
   | | | | | | | |____   | |     | |        | |     | | | | | | | | | |____    
   | | | | | | | |____|  | |     | |        | |     | | | | | | | | | |____|   
   | | | | | | | |       | |     | |     __ | |     | | | | | | | | | |        
   | \_/ \_/ | | |_____  | |_____ \ \___/ /  \ \___/ /  | | |_| | | | |_____   
    \__/\___/  |_______| |_______| \ ___ /    \ ___ /   |_|     |_| |_______|  

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
CRYSTAL23 job submission script for NHPC101 - Setting up

Job submission script installed date : $(date)
Job submission script version        : $code_version ($code_date)
Job submission script author         : $code_author ($code_contact)
Core script version                  : $core_version ($core_date)
Job submission script author         : $core_author ($core_contact)

$code_acknolg
$core_acknolg

EOF
}
#---- END_USER ----#

function get_scriptdir {
#---- BEGIN_USER ----# version number
    cat << EOF
================================================================================
    Note: all scripts should be placed into the same directory!
    Please specify your installation path.

    Default Option
    $HOME/etc/runCRYSTAL23

EOF
#---- END_USER ----#

    read -p " " SCRIPTDIR

    if [[ -z $SCRIPTDIR ]]; then
#---- BEGIN_USER ----# if input is empty, use default
        SCRIPTDIR=$HOME/etc/runCRYSTAL23
#---- END_USER ----#
    fi

    if [[ ${SCRIPTDIR: -1} == '/' ]]; then
        SCRIPTDIR=${SCRIPTDIR%/*}
    fi

    
    if [[ $SCRIPTDIR == '~' || $SCRIPTDIR == '~/'* ]]; then
        SCRIPTDIR="$HOME${SCRIPTDIR:1}"
    fi

    SCRIPTDIR=$(printf "%s\n" $SCRIPTDIR 2>&1 | sed -r 's/.*\:(.*)\:.*/\1/' | sed 's/[[:space:]]//g' | envsubst) # Ignore errors
    SCRIPTDIR=$(realpath $SCRIPTDIR)
    source_dir=$(realpath "$(dirname "$0")")
    if [[ $source_dir == $SCRIPTDIR ]]; then
        cat << EOF
--------------------------------------------------------------------------------
    ERROR: You cannot specify source directory as your working directory. 
    Your option:  $SCRIPTDIR

EOF
        exit
    else
        ls $SCRIPTDIR > /dev/null 2>&1
        if [[ $? == 0 ]]; then
            cat << EOF
--------------------------------------------------------------------------------
    Warning: Directory exists - current folder will be removed.

EOF
            rm -r $SCRIPTDIR
		fi
    fi
}

function set_exe {
#---- BEGIN_USER ----# version number
    cat << EOF
================================================================================
    Please specify the directory of CRYSTAL executables, 
    or the command to load CRYSTAL modules

    Default Option
    CRYSTAL/23v1.0.1-intel

EOF
#---- END_USER ----#
    
    read -p " " EXEDIR

    if [[ -z $EXEDIR ]]; then
#---- BEGIN_USER ----# if input is empty, use default
        EXEDIR='module load CRYSTAL/23v1.0.1-intel'
#---- END_USER ----#
    fi

    if [[ ! -d $EXEDIR && ($EXEDIR != *'module load'*) ]]; then
        cat << EOF
--------------------------------------------------------------------------------
    Error: Directory or command does not exist. Check your input: $EXEDIR

EOF
        exit
    fi

    if [[ $EXEDIR == *'module load'* ]]; then
        bash -lc "$EXEDIR" > /dev/null 2>&1
        if [[ $? != 0 ]]; then
            cat << EOF
--------------------------------------------------------------------------------
    Error: Module specified not available. Check your input: $EXEDIR

EOF
            exit
        fi
        # Remove modules to avoid conflicts
        printf '%s\n' "$EXEDIR" | sed 's|load|rm|g' | bash > /dev/null 2>&1
    fi
}

function set_mpi {
#---- BEGIN_USER ----# version number
    cat << EOF
================================================================================
    Please specify the directory of MPI executables or mpi modules

    Default Option
    RunEnv/Intel-2023.1.0

EOF
#---- END_USER ----#
    
    read -p " " MPIDIR

    if [[ -z $MPIDIR ]]; then
#---- BEGIN_USER ----# if input is empty, use default
        MPIDIR='module load RunEnv/Intel-2023.1.0'
#---- END_USER ----#
    else
		if [[ ! -d $MPIDIR && ($MPIDIR != *'module load'*) ]]; then
			cat << EOF
--------------------------------------------------------------------------------
    Error: Directory or command does not exist. Check your input: $MPIDIR

EOF
			exit
		fi
	fi

    if [[ $MPIDIR == *'module load'* ]]; then
        $MPIDIR > /dev/null 2>&1
        if [[ $? != 0 ]]; then
            cat << EOF
--------------------------------------------------------------------------------
    Error: Module specified not available. Check your input: $MPIDIR

EOF
            exit
        fi
        # Remove modules to avoid conflicts
        echo $MPIDIR | sed 's|load|rm|g' | bash > /dev/null 2>&1
    fi
}

function copy_scripts {
    mkdir -p $SCRIPTDIR
    cp $CTRLDIR/settings_template $SCRIPTDIR/settings

    cat << EOF
================================================================================
    Moving and modifying scripts at $SCRIPTDIR/
EOF
}

# Configure settings file

function set_settings {
    SETFILE=$SCRIPTDIR/settings

    # Values for keywords
    # sed -i "/SUBMISSION_EXT/a\.slurm" ${SETFILE}
#---- BEGIN_USER ----#
    sed -i "/NCPU_PER_NODE/a\128" $SETFILE
    sed -i "/NTHREAD_PER_PROC/a\ 1" $SETFILE
    # sed -i "/NGPU_PER_NODE/a\1" $SETFILE
    # sed -i "/QOS/a\standard" $SETFILE
    # sed -i "/PARTITION/a\standard" $SETFILE
    # sed -i "/TIME_OUT/a\3" $SETFILE
    sed -i "/JOB_TMPDIR/a\ default" $SETFILE
    sed -i "/OUTPUT_SOURCE/a\screen" $SETFILE
#---- END_USER ----#
    sed -i "/EXEDIR/a\ $EXEDIR" $SETFILE
    sed -i "/MPIDIR/a\ $MPIDIR" $SETFILE

    # Executable table

    LINE_EXE=$(grep -nw 'EXE_TABLE' $SETFILE)
    LINE_EXE=$(( ${LINE_EXE%:*} + 3 ))
#---- BEGIN_USER ----# MPI+executable options
    sed -i "$LINE_EXE"a'\
pcrys      mpiexec -np ${V_NP}                                          Pcrystal                                                     Parallel crystal calculation\
mppcrys    mpiexec -np ${V_NP}                                          MPPcrystal                                                   Massive parallel crystal calculation\
pprop      mpiexec -np ${V_NP}                                          Pproperties                                                  Parallel properties calculation\
scrys      mpiexec -np 1                                                crystal < INPUT                                              Serial crystal calculation OMP\
pprop      mpiexec -np 1                                                properties < INPUT                                           Serial properties calculation OMP' $SETFILE
#---- END_USER ----#

    # Input file table

    LINE_PRE=$(grep -nw 'PRE_CALC' $SETFILE)
    LINE_PRE=$(( ${LINE_PRE%:*} + 3 ))
#---- BEGIN_USER ----# Files with [jobname] or [job]
    sed -i "$LINE_PRE"a'\
[job].d12            INPUT                Crystal input file\
[job].d3             INPUT                Properties input file\
[job].gui            fort.34              Geometry input\
[job].POINTCHG       POINTCHG.INP         Dummy atoms with 0 mass and given charge' $SETFILE
#---- END_USER ----#

    # Reference file table

    LINE_REF=$(grep -nw 'REF_FILE' $SETFILE)
    LINE_REF=$(( ${LINE_REF%:*} + 3 ))
#---- BEGIN_USER ----# Files with [refname] or [ref]
    sed -i "$LINE_REF"a'\
[ref].f9             fort.20              Last step wavefunction - crystal input\
[ref].f9             fort.9               Last step wavefunction - properties input\
[ref].OPTINFO        OPTINFO.DAT          Optimisation restart data\
[ref].FREQINFO       FREQINFO.DAT         Frequency restart data\
[ref].freqtsk/       *                    Frequency restart data multitask\
[ref].BORN           BORN.DAT             Born tensor\
[ref].TENS_RAMAN     TENS_RAMAN.DAT       Raman tensor\
[ref].f13            fort.13              Binary reducible density matrix\
[ref].f28            fort.28              Binary IR intensity restart data\
[ref].f80            fort.81              Wannier funcion - input\
[ref].f31            fort.32              Derivative of density matrix' $SETFILE
#---- END_USER ----# 

    # Post-processing file table

    LINE_POST=$(grep -nw 'POST_CALC' $SETFILE)
    LINE_POST=$(( ${LINE_POST%:*} + 3 ))
#---- BEGIN_USER ----# Output files
    sed -i "$LINE_POST"a'\
[job].ERROR          fort.87              Error report\
[job].gui            fort.34              Geometry, CRYSTAL fort34 format\
[job].xyz            fort.33              Geometry, non-periodic xyz format\
[job].cif            GEOMETRY.CIF         Geometry, cif format (CIFPRT/CIFPRTSYM)\
[job].FINDSYM        FINDSYM.DAT          Geometry, for FINDSYM\
[job].GAUSSIAN       GAUSSIAN.DAT         Geometry, for Gaussian98/03\
[job].STRUC          STRUC.INCOOR         Geometry, STRUC.INCOOR format\
[job].f9             fort.9               Last step wavefunction - crystal output\
[job].f98            fort.98              Formatted wavefunction\
[job].PPAN           PPAN.DAT             Mulliken population\
[job].SCFLOG         SCFOUT.LOG           SCF output per step\
[job].OPTINFO        OPTINFO.DAT          Optimisation restart data\
[job].HESSOPT        HESSOPT.DAT          Hessian matrix per optimisation step\
[job].optstory/      opt*                 Optimised geometry per step \
[job].FREQINFO       FREQINFO.DAT         Frequency restart data\
[job].freqtsk/       FREQINFO.DAT.tsk*    Frequency restart data multitask\
[job].f13            fort.13              Binary reducible density matrix\
[job].f28            fort.28              Binary IR intensity restart data\
[job].f80            fort.80              Wannier funcion - output\
[job].scanmode/      SCAN*                Displaced geometry along scanned mode\
[job].f25            fort.25              Data in Crgra2006 format\
[job].PHONBANDS      PHONBANDS.DAT        Phonon bands xmgrace format\
[job].PHONDOS        PHONDOS.DAT          Phonon DOS xmgrace format\
[job].IRDIEL         IRDIEL.DAT           IR dielectric function\
[job].IRREFR         IRREFR.DAT           IR refractive index\
[job].IRSPEC         IRSPEC.DAT           IR absorbance and reflectance\
[job].BORN           BORN.DAT             Born tensor\
[job].RAMSPEC        RAMSPEC.DAT          Raman spectra\
[job].TENS_RAMAN     TENS_RAMAN.DAT       Raman tensor\
[job].EOSINFO        EOSINFO.DAT          QHA and equation of states information\
[job].f31            fort.31              Derivative of density matrix / Proeprties 3D grid data\
[job].GRED           GRED.DAT             Real space information for cryapi_inp\
[job].KRED           KRED.DAT             K space information for cryapi_inp\
[job].DIEL           DIEL.DAT             Dielectric constants\
[job].BAND           BAND.DAT             Band xmgrace format \
[job].DOSS           DOSS.DAT             DOS xmgrace format\
[job]_CHG.CUBE       DENS_CUBE.DAT        3D charge density Gaussian CUBE format\
[job].RHOLINE        RHOLINE.DAT          1D charge density and gradient\
[job]_SPIN.CUBE      SPIN_CUBE.DAT        3D spin density CUBE format\
[job]_POT.CUBE       POT_CUBE.DAT         3D electrostatic potential CUBE format  \
[job].POTC           POTC.DAT             Electrostatic potential and derivatives\
[job].f35            fort.35              Fermi surface plot data\
[job].SIGMA          SIGMA.DAT            Electrical conductivity\
[job].SEEBECK        SEEBECK.DAT          Seebeck coefficient\
[job].SIGMAS         SIGMAS.DAT           SigmaS\
[job].KAPPA          KAPPA.DAT            Thermal conductivity\
[job].TDF            TDF.DAT              Distribution function\
[job].SURFRHOO       SURFRHOO.DAT\
[job].SURFSPDE       SURFSPDE.DAT\
[job].SURFGRHO       SURFGRHO.DAT\
[job].SURFLAPP       SURFLAPP.DAT\
[job].SURFLAPM       SURFLAPM.DAT\
[job].SURFKKIN       SURFKKIN.DAT\
[job].SURFGKIN       SURFGKIN.DAT\
[job].SURFVIRI       SURFVIRI.DAT\
[job].SURFELFB       SURFELFB.DAT\
[job].TRAJGRAD       TRAJGRAD.DAT\
[job].MOLGRAPH       MOLGRAPH.DAT\
[job].TRAJMOLG       TRAJMOLG.DAT\
[job].P2DCRYIN       P2DCRYIN.DAT' $SETFILE
#---- END_USER ----#

    # Job submission file template - should be placed at the end of file

#---- BEGIN_USER ----# 
    cat << EOF >> $SETFILE
----------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------

EOF
    cat << EOF
================================================================================
    Paramters specified in $SETFILE.

EOF
}
#---- END_USER ----#

# Configure user alias

function set_commands {
    bgline=$(grep -nw "# >>> begin CRYSTAL23 job submitter settings >>>" $HOME/.bashrc)
    edline=$(grep -nw "# <<< finish CRYSTAL23 job submitter settings <<<" $HOME/.bashrc)

    if [[ ! -z $bgline && ! -z $edline ]]; then
        bgline=${bgline%%:*}
        edline=${edline%%:*}
        sed -i "$bgline,${edline}d" $HOME/.bashrc
    fi
#---- BEGIN_USER ----# Alias commands. The 'chmod' command should be kept unmodified
    echo "# >>> begin CRYSTAL23 job submitter settings >>>" >> $HOME/.bashrc
    echo "alias Pcrys23='$CTRLDIR/run_job -x pcrys -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias MPPcrys23='$CTRLDIR/run_job -x mppcrys -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Pprop23='$CTRLDIR/run_job -x pprop -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Scrys23='$CTRLDIR/run_job -x scrys -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Sprop23='$CTRLDIR/run_job -x sprop -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Xcrys23='$CTRLDIR/run_job -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias SETcrys23='cat $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias HELPcrys23='bash $CONFIGDIR/run_help gensub'" >> $HOME/.bashrc
    echo "chmod -R 'u+r+w+x' $CTRLDIR" >> $HOME/.bashrc
    echo "chmod 'u+r+w+x' $CONFIGDIR/run_help" >> $HOME/.bashrc
    echo "# <<< finish CRYSTAL23 job submitter settings <<<" >> $HOME/.bashrc
#---- END_USER ----# 
    bash $CONFIGDIR/run_help
}

# Main I/O function
## Disambiguation : Here is a historical problem
## Variables and functions with 'script' in configure script refer to the user's local settings file and its directory
## In the current implementation, ${SCRIPTDIR} only has 1 file, i.e., user-defined settings file
## Executable scripts are now centralized and shared in ${CTRLDIR}
## For executable scripts, ${SCRIPTDIR} refer to their own directory. ${SETTINGS} refers to local settings file. 
CONFIGDIR=$(realpath $(dirname $0))
CTRLDIR=$(realpath ${CONFIGDIR}/../)

welcome_msg
get_scriptdir
copy_scripts
set_exe
set_mpi
set_settings
set_commands
