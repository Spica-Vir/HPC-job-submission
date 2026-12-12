#!/bin/bash

#---- BEGIN_USER ----# A reminder of providing version & other information to version_control.txt file. All 'CRYSTAL17' should be substituted
function welcome_msg {
    core_version=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,22,11))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_date=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,33,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_author=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,54,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_contact=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,75,31))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    core_acknolg=$(grep 'core' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,106,length($0)))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_version=$(grep 'VASP6' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,22,11))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_date=$(grep 'VASP6' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,33,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_author=$(grep 'VASP6' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,54,21))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_contact=$(grep 'VASP6' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,75,31))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
    code_acknolg=$(grep 'VASP6' $CTRLDIR/version_control.txt | awk '{printf("%s", substr($0,106,length($0)))}' | awk '{sub(/^ */, ""); sub(/ *$/, "")}1')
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
VASP6 job submission script for zenith - Setting up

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
    $HOME/etc/runVASP6

EOF
#---- END_USER ----#

    IFS= read -r -p " " SCRIPTDIR || exit 1

    if [[ -z $SCRIPTDIR ]]; then
#---- BEGIN_USER ----# if input is empty, use default
        SCRIPTDIR=$HOME/etc/runVASP6
#---- END_USER ----#
    fi

    if [[ ${SCRIPTDIR: -1} == '/' ]]; then
        SCRIPTDIR=${SCRIPTDIR%/*}
    fi

    if [[ ${SCRIPTDIR:0:1} == '~' ]]; then
        SCRIPTDIR="$HOME${SCRIPTDIR:1}"
    fi

    SCRIPTDIR=$(printf "%s\n" $SCRIPTDIR 2>&1 | sed -r 's/.*\:(.*)\:.*/\1/' | sed 's/[[:space:]]//g' | envsubst) # Ignore errors
    SCRIPTDIR=$(realpath -m $SCRIPTDIR)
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
    Please specify the directory of VASP executables, 
    or the command to load VASP modules

    Default Option
    module load VASP_VTST6.5.1

EOF
#---- END_USER ----#
    
    read -p " " EXEDIR

    if [[ -z $EXEDIR ]]; then
#---- BEGIN_USER ----# if input is empty, use default
        EXEDIR='module load VASP_VTST6.5.1'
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
    <empty>

EOF
#---- END_USER ----#
    
    read -p " " MPIDIR

    if [[ -z $MPIDIR ]]; then
#---- BEGIN_USER ----# if input is empty, use default
        MPIDIR=''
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
        printf '%s\n' "$MPIDIR" | sed 's|load|rm|g' | bash > /dev/null 2>&1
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
    # sed -i "/SUBMISSION_EXT/a\.slurm" $SETFILE
#---- BEGIN_USER ----#
    sed -i "/NCPU_PER_NODE/a\12" $SETFILE
    sed -i "/NTHREAD_PER_PROC/a\ 1" $SETFILE
    sed -i "/NGPU_PER_NODE/a\100" $SETFILE
    # sed -i "/BUDGET_CODE/a\ $BUDGET_CODE" $SETFILE
    # sed -i "/QOS/a\standard" $SETFILE
    # sed -i "/PARTITION/a\standard" $SETFILE
    # sed -i "/TIME_OUT/a\3" $SETFILE
    sed -i "/JOB_TMPDIR/a\ default" $SETFILE
    sed -i "/OUTPUT_SOURCE/a\OUTCAR" $SETFILE
#---- END_USER ----#
    sed -i "/EXEDIR/a\ $EXEDIR" $SETFILE
    sed -i "/MPIDIR/a\ $MPIDIR" $SETFILE

    # Executable table

    LINE_EXE=$(grep -nw 'EXE_TABLE' $SETFILE)
    LINE_EXE=$(( ${LINE_EXE%:*} + 3 ))
    #---- BEGIN_USER ----# MPI+executable options
    sed -i "$LINE_EXE"a'\
std        mpirun -np ${V_NP} --bind-to core                            vasp_std                                                     Standard parallel VASP\
ncl        mpirun -np ${V_NP} --bind-to core                            vasp_ncl                                                     Non-collinear parallel VASP\
gam        mpirun -np ${V_NP} --bind-to core                            vasp_gam                                                     Gamma-only parallel VASP' $SETFILE
#---- END_USER ----#

    # Input file table

    LINE_PRE=$(grep -nw 'PRE_CALC' $SETFILE)
    LINE_PRE=$(( ${LINE_PRE%:*} + 3 ))
#---- BEGIN_USER ----# Files with [jobname] or [job]
    sed -i "$LINE_PRE"a'\
[job].in             INCAR                Input parameters\
[job].vasp           POSCAR               Geometry input\
[job].kpt            KPOINTS              K point grid\
[job].pp             POTCAR               Pseudopotential file\
[job].in.h5          vaspin.h5            Input file in H5 format' $SETFILE
#---- END_USER ----#

    # Reference file table

    LINE_REF=$(grep -nw 'REF_FILE' $SETFILE)
    LINE_REF=$(( ${LINE_REF%:*} + 3 ))
#---- BEGIN_USER ----# Files with [refname] or [ref]
    sed -i "$LINE_REF"a'\
[ref].chg            CHGCAR               Charge density file\
[ref].opt.vasp       POSCAR               Optimized atomic positions\
[ref].pp             POTCAR               Pseudopotential file\
[ref].wave           WAVECAR              Wavefunction file\
[ref].wave.h5        vaspwave.h5          Wavefunction file in H5 format' $SETFILE
#---- END_USER ----# 

    # Post-processing file table

    LINE_POST=$(grep -nw 'POST_CALC' $SETFILE)
    LINE_POST=$(( ${LINE_POST%:*} + 3 ))
#---- BEGIN_USER ----# Output files
    sed -i "$LINE_POST"a'\
[job].plt.chg        CHG                  Charge density file for visualization\
[job].chg            CHGCAR               Charge density file\
[job].opt.vasp       CONTCAR              Optimized atomic positions\
[job].dos            DOSCAR               Density of states file\
[job].eigen          EIGENVAL             Eigenvalue file\
[job].elf            ELFCAR               Electron localization function file\
[job].1bz.kpt        IBZKPT               Explicit 1st Brillouin zone k-points\
[job].pot            LOCPOT               Local potential file\
[job].oszi           OSZICAR              Information on each electronic and ionic SCF step\
[job].par.chg        PARCHG               Partial charge densities\
[job].corr           PCDAT                Pair correlation function\
[job].md.out         REPORT               MD output\
[job].tmp            TMPCAR               Temporary file\
[job].xml            vasprun.xml          Output file in XML format\
[job].out.h5         vaspout.h5           Output file in H5 format\
[job].wave           WAVECAR              Wavefunction file\
[job].wave.h5        vaspwave.h5          Wavefunction file in H5 format\
[job].dwave          WAVEDER              Derivative of wave functions with respect to k point\
[job].traj.vasp      XDATCAR              Ionic configuration for each output step of MD' $SETFILE
#---- END_USER ----#

    # Job submission file template - should be placed at the end of file

#---- BEGIN_USER ----# 
    cat << EOF >> $SETFILE
----------------------------------------------------------------------------------------
# MPI
export OMPI_MCA_coll_hcoll_enable=0
export OMPI_MCA_rmaps_base_mapping_policy="ppr:\${V_NG}:node:PE=\$OMP_NUM_THREADS"

# theadings
export OMP_NUM_THREADS=\${V_NT}
export OMP_PLACES=cores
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
    bgline=$(grep -nw "# >>> begin VASP6 job submitter settings >>>" $HOME/.bashrc)
    edline=$(grep -nw "# <<< finish VASP6 job submitter settings <<<" $HOME/.bashrc)

    if [[ ! -z $bgline && ! -z $edline ]]; then
        bgline=${bgline%%:*}
        edline=${edline%%:*}
        sed -i "$bgline,${edline}d" $HOME/.bashrc
    fi
#---- BEGIN_USER ----# Alias commands. The 'chmod' command should be kept unmodified
    echo "# >>> begin VASP6 job submitter settings >>>" >> ${HOME}/.bashrc
    echo "alias Pvasp6='$CTRLDIR/run_job -x std -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Pvasp6_g='$CTRLDIR/run_job -x gam -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Pvasp6_nc='$CTRLDIR/run_job -x ncl -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias Xvasp6='$CTRLDIR/run_job -set $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias SETvasp6='cat $SCRIPTDIR/settings'" >> $HOME/.bashrc
    echo "alias HELPvasp6='source $CONFIGDIR/run_help gensub'" >> $HOME/.bashrc
    echo "chmod -R 'u+r+w+x' $CTRLDIR" >> $HOME/.bashrc
    echo "chmod 'u+r+w+x' $CONFIGDIR/run_help" >> $HOME/.bashrc
    echo "# <<< finish VASP6 job submitter settings <<<" >> $HOME/.bashrc
#---- END_USER ----# 
    bash $CONFIGDIR/run_help
}

# Main I/O function
## Disambiguation : Here is a historical problem
## Variables and functions with 'script' in configure script refer to the user's local settings file and its directory
## In the current implementation, ${SCRIPTDIR} only has 1 file, i.e., user-defined settings file
## Executable scripts are now centralized and shared in ${CTRLDIR}
## For executable scripts, ${SCRIPTDIR} refer to their own directory. ${SETTINGS} refers to local settings file. 
CONFIGDIR=$(realpath "$(dirname "$0")")
CTRLDIR=$(realpath "$CONFIGDIR/../")

welcome_msg
get_scriptdir
copy_scripts
set_exe
set_mpi
set_settings
set_commands
