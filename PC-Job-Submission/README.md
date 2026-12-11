# General job submitter for Lab Servers

A general job submission script for parallel programs for desktop servers without a batch system. Based on Linux Bash Shell.

## Quick reference

Here the configuration of 'VASP6' is used as the example. 

### Commands and corresponding in-line flags

**Nomenclature**  

Upper case letter(s) for job definition + lower case letters for executable + version number

| COMMAND     | FLAGS                       | DEFINITION                                                   |
|:------------|:---------------------------:|:-------------------------------------------------------------|
| `Pvasp6`    | -in -nd -nc -nt -wt -ref    | Run parallel VASP6 standard version                          |
| `Pvasp6_nc` | -in -nd -nc -nt -wt -ref    | Run parallel VASP6 non-collinear version                     |
| `Pvasp6_g`  | -in -nd -nc -nt -wt -ref    | Run parallel VASP6 Gamma-only version                        |
| `Xvasp6`    | -x -in -nd -nc -nt -wt -ref | Run user-defined multiple jobs (see advanced section)        |
| `Gvasp6`    | -in -nd -nc -nt -wt -ref    | Run parallel VASP6 standard version on GPU                   |
| `Gvasp6_nc` | -in -nd -nc -nt -wt -ref    | Run parallel VASP6 non-collinear version on GPU              |
| `Gvasp6_g`  | -in -nd -nc -nt -wt -ref    | Run parallel VASP6 Gamma-only version on GPU                 |
| `XGvasp6`   | -x -in -nd -nc -nt -wt -ref | Run user-defined multiple jobs on GPU (see advanced section) |
| `SETvasp6`  | No flag                     | Print the local (user-defined) 'settings' file on screen     |
| `HELPvasp6` | No flag                     | Print instructions on screen                                 |

### Command-line flags

In the table below are listed command line flags for script `run_job`. The sequence of flags is arbitrary.

| FLAG         | FORMAT | DEFINITION                                                                            |
|:-------------|:------:| :-------------------------------------------------------------------------------------|
| `-set`       | str    | path to the settings file that define the variables                                   |
| `-x`         | str    | executable lables; see the `LABEL` column of `EXE_TABLE`                              |
| `-np`        | int    | optional, total number of processes (default: `NCPU_PER_NODE` if `-ng 0`; else `-ng`) |
| `-nt`        | int    | optional, number of threads per process (default: `NTHREAD_PER_PROC`)                 |
| `-ng`        | int    | optional, total number of GPUs (default: 0)                                           |
| `-wt`        | str    | optional, walltime per calculation in `hh:mm`                                         |
| `-in`        | str    | input file(s)                                                                         |
| `-ref`       | str    | optional, name of the previous run                                                    |
| `-help`      | -      | Print instructions. Already integrated in command `HELPvasp6`                         |

Note there is no default multi-threading places, but if the multiply of `-np` and `-nt` exceeds the max allowed cores per node (NCPU_PER_NODE), a warning message is generated for the potential sub-core level multithreading.

### Keywords and default values

Parameters are defined in local 'settings' file.
By default it is in `$HOME/etc/runVASP6/` directory.

| KEYWORD                   | DEFAULT VALUE | DEFINITION                                                              |
|:--------------------------|:-------------:|:------------------------------------------------------------------------|
| `SUBMISSION_EXT`          | -             | Not used                                                                |
| `NCPU_PER_NODE`           | 8             | Max number of processors *on the machine*                               |
| `MEM_PER_NODE`            | -             | Not used                                                                |
| `NTHREAD_PER_PROC`        | 1             | Default number of threads                                               |
| `NGPU_PER_NODE`           | 1             | Default number of GPUs *on the machine*                                 |
| `GPU_TYPE`                | -             | Not used                                                                |
| `BUDGET_CODE`             | -             | Not used                                                                |
| `QOS`                     | -             | Not used                                                                |
| `PARTITION`               | -             | Not used                                                                |
| `TIME_OUT`                | -             | Not used                                                                |
| `JOB_TMPDIR`              | \[depends\]   | The temporary directory for data files generated during a job           |
| `OUTPUT_SOURCE`           | screen        | The standard output source. Check the example of VASP if screen output is not the main source |
| `EXEDIR`                  | \[depends\]   | Directory of executable / Module load command                           |
| `MPIDIR`                  | \[depends\]   | Directory of MPI / Module load command, left empty if it is auto-loaded |
| `EXE_TABLE`               | \[Table\]     | Label (for -x flag) + MPI & executable option combinations              |
| `PRE_CALC`                | \[Table\]     | Saved and temporary names of input files (see following sections)       |
| `REF_FILE`                | \[Table\]     | Saved and temporary names of reference files (see following sections)   |
| `POST_CALC`               | \[Table\]     | Saved and temporary names of output files (see following sections)      |
| `JOB_SUBMISSION_TEMPLATE` | -             | Not used                                                                |

## New user: Basic instructions

Here the configuration of 'VASP6' is used as the example. 

### Configure the job submission script

The following steps are necessary to set up a local 'settings' file, where values of keywords are configured according to your local environment:

1. Execute the following command and launch the script. Change `VASP6/config_VASP6.sh` accordingly if another executable is to be used. The path is consistent with this GitHub repo.  

``` console
~$ bash ~/GitHub/Spica-Vir/HPC-job-submission/PC-Job-Submission/VASP6/config_VASP6.sh
```

2. Specify the directory of 'settings' file. By default, it is `$HOME/etc/runVASP6/settings`.  
3. Specify the directory / command of executable. Typically default value is sufficient. Press 'Enter' to continue.  
4. Specify the directory / command of MPI executable. Typically default value is sufficient. Press 'Enter' to continue.  
5. After the instruction is printed out, use the following command to enable commands:

``` console
~$ source ~/.bashrc
```

### Use commands

After configuration, commands to parallel jobs are defined in `~/.bashrc`, which is automatically run every time the user logs in.
Detailed definitions of commands can be found in the previous section and by `HELPvasp6` command.
For example, the following command runs a VASP job for 'mgo.in'.
The job uses 4 processes and 1 thread per process.
Different from shared computation resources, the default walltime is infinite.

``` console
~$ Pvasp6 -in mgo.in -np 4
```

Alternatively, `-ng` flag can be specified for GPU jobs.
Then by default `-np` equals to `-ng` to allocate one process per GPU.
The following job requests 1 GPU and 8 core-level threadings, when `NCPU_PER_NODE` is greater than 8.
The walltime is 1 hour.

``` console
$ Pvasp6 -in mgo.in -ng 1 -nt 8 -wt 01:00
```

It is highly recommended to run jobs in the same directory as input files, though in principle, the user can submit jobs from a separate directory.
This feature is rarely tested and might lead to unexpected results --- and somewhat meaningless because all the job-related files, including output and log files, are stored in the input directory.

### Common Outputs

Although parallel codes differ from each other, 3 common outputs are generated. 

**.out / .screen.out file**  
Output information of the code.
Also includes the input file and basic information from the job submission script, such as the path to the ephemeral directory and files copied.
If the main output is not the screen output (e.g., OUTCAR vs. OSZICAR for VASP), a soft link is created for the main output as '.out', and the screen output is available locally as '.screen.out'.

**.log file**  
A verbose version output, error and warning messages (screen outputs) of job submission script & MPI, for debugging.
Besides the basic information included in .out file, it includes the list of scripts and commands used, synchronization of files and the list of files in the ephemeral directory.
The main output from software is not included.

### When a job terminates

There are 5 probable occasions of job termination. If an ephemeral directory is defined, i.e., `JOB_TMPDIR` in settings is not 'nodir', temporary files generated during calculation might be either in the output directory or in the ephemeral directory.

1. For normal termination, all the non-empty files are kept in the output directory, with `SAVED` names. The ephemeral directory will be removed.  
2. If the job is terminated due to exceeding walltime, same as normal termination.  
3. If the job is terminated due to error, same as normal termination.  
4. If the job is killed by user by software executable (e.g., `pkill vasp_std`),  same as normal termination.  
5. If the job is killed by user by running script (e.g., `pkill run_job`), the ephemeral directory remains intact. The user can refer to '.out' file or '.log' file for the path to ephemeral directory and manually move them to output directory. Note that all the inputs are copied from local so there is not need to copy inputs back.  

### How to use settings file

The settings file is a dictionary for reference.
Although all the necessary keywords are configured automatically, the user can always change the value of keywords according to their needs.
Refer to advanced section for more information.


## Experienced user & Developer: Advanced instructions

### Multiple jobs and 'X' command

The 'X' command allows the maximum flexibility for users to define a batch job.
Taking VASP6 as the example, using `Xvasp6` can sequentially run multiple jobs.
The following code illustrates how to integrate SCF and band calculations of mgo into a single run:

``` console
$ Xvasp6 -x std -np 24 -in mgo.in -ref no -x std -in band.in -ref mgo
```

To run `Xvasp6` command, the number of in-line flags should follow certain rules:

1. `-np` `-nt` `-ng` flags should appear at most once. If not specified, `NCPU_PER_NODE` are `NTHREAD_PER_PROC` are read from settings file and `-ng` is set to 0.  
2. `-x` `-in` flags should be always in the same length, otherwise error is reported. 
3. `-wt` flags should have either 0 length or the same length as `-x`. If unspecified, the script will wait until the corresponding job terminates. Otherwise this flag defines the walltime for individual jobs. 
4. `-ref` flags should have either 0 length or the same length as `-x`. If no reference is needed for a specific job only, 'no' should be specified. See the line above.

When job terminates, the output of each calculation is available in corresponding .out and .log files.
If input files have the same name, for example, mgo.d12 and mgo.d3, the output will be attached in the same .out file, i.e., mgo.out, with a warning message dividing the files.
Check [testcase of CRYSTAL17 on CX1](https://github.com/cmsg-icl/crystal_shape_control/tree/main/Imperial-HPC-Job-Submission/CRYSTAL17/testcase).

### Edit the local 'settings' file

In the current implementation, 'settings' is the only file in local environment, which can be edited by the user according to needs.
When formatting the 'settings' file, please be noted:

1. Empty lines between keywords and their values are forbidden.  
3. Multiple-line values for keywords other than `EXE_TABLE`, `PRE_CALC`, `FILE_EXT` and `POST_CALC` are forbidden.  
4. Dashed lines and titles for 'table-like' keywords are used as separators and are not allowed to be removed.  

**`JOB_TMPDIR`**

3 options are available for this keywords:

1. Left blank for 'default' : The temporary directory will be created as a sub-directory in the input directory, with name `jobname_tmpdir/`  
2. 'nodir' : The job will be run in the current directory and no copy/delete happens. Applicable if the code has bulit-in temporary file management system or requires minimum I/O (usually the case for serial jobs). Job and post-processing scripts are named as `Job_script_jobname` and `Post_script_jobname`, which will be removed at the end of the job.  
3. A given directory, such as `/tmp` : The temporary directory will be created as a sub-directory under the given one, with the name`jobname_tmpdir`.

**`EXE_TABLE`** 
For each job submission script, multiple executables can be placed in the same directory, `EXEDIR`.
The corresponding commands to launch the executables are listed in `EXE_TABLE`.
The following table gives information of each column. 

| NAME                  | RECOGNIZABLE LENGTH | EXPLANATION                                                               |
|:----------------------|:-------------------:| :-------------------------------------------------------------------------|
| `LABEL`               | 11                  | Alias of MPI+executable combination. Input of `-x` flag. No space allowed |
| `MPI & OPTION`        | 61                  | In-line commands of MPI, such as 'mpiexec'.                               |
| `EXECUTABLE & OPTION` | 61                  | In-line commands of executable                                            |
| `DEFINITION`          | Not read            | Definitions for reference                                                 |

One can use `${V_NP}` and `[job]` for `MPI & OPTION`, such as `mpiexec -np ${V_NP} gulp-mpi < [job].gin`.

**`PRE_CALC`, `REF_FILE` and `POST_CALC`**

Both tables function as file references before computation.
Although `PRE_CALC` and `REF_FILE` share almost the same rules (see below), it is recommended that files with the same name as input file (the value of `-in` flag) should be listed in the former and the input reference (`-ref` flag) listed in the latter.
The `SAVED` column specifies the file names in input directory, while `TEMPORARY` specifies the file names in ephemeral directory.
Lengths of both `SAVED` and `TEMPORARY` columes should be 21 characters to ensure the values can be read.
The `DEFINITION` column will not be scanned.
This part is skipped if `JOB_TMPDIR` is 'nodir'.

In practice, `run_job` scans all the formats listed and moves all the matching files forward and backward.
Missing files will in any case not lead to abruption of jobs since file existence has been checked when before launching calculations.
However, the priority changes when duplicate files are found in destination directory (ephemeral for `PRE_CALC` and `REF_FILE`, input for `POST_CALC`).
In all cases, that would lead to a warning message in both .out and .log files:

1. When duplicate file is defined in `PRE_CALC`, `run_job` will cover the old one with the new entry, unless the old one is the file specified by `-in` flag.  
2. When duplicate file is defined in `REF_FILE`, `run_job` will ignore the new entry and keep the old one.  
3. When duplicate file is defined in `POST_CALC`, `run_job` will cover the old one with the new entry  

**A 'pesudo' regular expression scheme**

To ensure the generality, a 'pseudo' regular expression is used. Note that not all the sym

| SYMBOL  | Definition                                                                                  |
|:--------|:--------------------------------------------------------------------------------------------|
| `[job]` | Value of `-in` flag without extension and upper-level folder                                | 
| `[ref]` | Value of `-ref` flag without extension and upper-level folder                               |
| `*`     | Match any character for any times. A single `*` in destination means keep the original name |
| `/ `    | Creat a folder rather than copy as files                                                    |

Note:

1. Typically the `text*` expression is used in `SAVED` column and `*` is used in 'TEMPORARY' column. `/` can be used in both.  
2. In `SAVED` colume, both `PRE_CALC` and `POST_CALC` allow `[job]` only, while `REF_FILE` allows `[ref]` only.  
3. In practice, any text begins with `[job` or `[ref` and ends with `]` are recognized and substituted. In fact, in files configured earlier, keywords `[jobname]` and `[refname]` were used. New keywords are adopted to spare space for command options.  
4. In principle, `[job]` and `[ref]` can be placed at any part of the file name, but it is strongly recommended to keep them as the 1st part of the file name to keep the consistency.

**`${V_VARIABLE}`**

Variable symbols `${V_VARIABLE}` were defined in CX1 and ARCHER2 job sumbission scripts to generate inputs for batch systems. The only one that has been used here is defined below.

| SYMBOL         | Definition      |
|:---------------|:----------------|
| `${V_ND}`      | Number of nodes |

### Structure of the repository

Scripts in the main folder, i.e., `run_job` and `settings_template` are common scripts for job submission and post processing, of which the former is executable. `settings_template` will be named as `settings` after being configured.

`run_job` - Process the options in command line, run necessary checks (file existence, walltime and node format), move and rename input files from the home directory to the ephemeral directory and launch (usually) parallel jobs.  
`settings_template` - A formatted empty list of keywords. It will be configured when running configure scripts such as `config_VASP6.sh`.  
`version_control.txt` - Information of version numbers and authorship.

In the sub-folders with specific names of simulation codes.
Taking VASP6 as the example, the configuration file is `config_VASP6.sh`, which is called during installation.
The `run_help` script (a rather easy one) is launched by `HELPvasp6` command.
The `settings_example_VASP6` gives an example of configured settings file.

### How to generate a configuration file

Configurations scripts `config_CODE.sh` and help information `run_help` (a rather simple one) are code-specific so are stored separately in sub-folders with code names.
Typically the core sriptes `gen_sub` `run_exec` and `post_proc` do not need revision unless bug is identified.
Examples (`config_example_CRYSTAL23.sh` and `run_help_example_CRYSTAL23`) are placed in the main directory for illustrating proposes.
Several considerations suggested:

1. Title line and version number, which should be provided in a separate file [version\_control.txt](https://github.com/Spica-Vir/HPC-job-submission/blob/main/PC-Job-Submission/version_control.txt), which has clear instructions for reference.  
4. Executable directory: The default executable directory or `module load` command  
5. MPI directory: The default executable directory or `module load` command   
6. Default parameters for parallel jobs: Cores per node and GPUs
7. `EXE_TABLE`: The correct in-line commands to launch the job and a simple alias for it  
8. `PRE_CALC`: General format of inputs  
9. `REF_FILE`: General format of references  
10. `POST_CALC`: General format of outputs  
12. Alias: Check the nomenclature of commands in quick reference

## Program specific instructions

### VASP6

**Default settings file**

`$HOME/etc/runVASP6/settings`

**Default executable**

Version 6.5.1 - VTS compiled with NvHPC 25.11 + cuda 13.0, on zenith

All executables are compiled with multi-threading.

| LABEL | ACTUAL IN-LINE COMMAND           |
|:-----:|:---------------------------------|
| std   | mpiexec -np ${V\_NP} --mca coll_hcoll_enable 0 --map-by slot:PE=$OMP_NUM_THREADS --bind-to core vasp_std | 
| ncl   | mpiexec -np ${V\_NP} --mca coll_hcoll_enable 0 --map-by slot:PE=$OMP_NUM_THREADS --bind-to core vasp_ncl |
| gam   | mpiexec -np ${V\_NP} --mca coll_hcoll_enable 0 --map-by slot:PE=$OMP_NUM_THREADS --bind-to core vasp_gam |

**Default ephemeral directory**

default

**Commands**  
`Pvasp6` `Pvasp6_g` `Pvasp_ncl` `Xvasp6` `SETvasp6` `HELPvasp6`

### CRYSTAL23

**Default settings file**

`$HOME/etc/runCRYSTAL23/settings`

**Default executable**

Version 1.0.1 compiled with Intel OneAPI 2023.1.0

All executables are compiled with multi-threading.

| LABEL   | ACTUAL IN-LINE COMMAND           |
|:-------:|:---------------------------------|
| pcrys   | mpiexec -np ${V\_NP} Pcrystal    | 
| mppcrys | mpiexec -np ${V\_NP} MPPcrystal  |
| pporp   | mpiexec -np ${V\_NP} Pproperties |
| scrys   | crystal < INPUT                  |
| sprop   | properties < INPUT               |

**Default ephemeral directory**

default

**Commands**  
`Pcrys23` `MPPcrys23` `Pprop23` `Scrys23` `Sprop23` `Xcrys23` `SETcrys23` `HELPcrys23`

### CRYSTAL17

Decommissioned 

| LABEL   | ACTUAL IN-LINE COMMAND |
|:-------:|:-----------------------|
| pcrys   | mpiexec Pcrystal       | 
| mppcrys | mpiexec MPPcrystal     |
| pporp   | mpiexec Pproperties    |
| scrys   | crystal < INPUT        |
| sprop   | properties < INPUT     |

**Default ephemeral directory**

default

**Commands**

`Pcrys17` `MPPcrys17` `Pprop17` `Scrys17` `Sprop17` `Xcrys17` `SETcrys17` `HELPcrys17`
