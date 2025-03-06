#!/usr/bin/env bash

set -xe

PDB_FILEPATH=6fyw_cleaned.pdb

# grep -v HETATM ${PDB_FILEPATH} | grep -v CONECT ${PDB_FILEPATH} > o.pdb

# gmx_mpi pdb2gmx -f o.pdb -o o.gro -water tip3p -ff charmm36-jul2022 -ignh
# gmx_mpi editconf -f o.gro -o o_box.gro -d 1 -bt cubic

# Energy minimization in a vacuum to assuage steric clashes and weird positions
# gmx_mpi grompp -v -f em_vacuum.mdp -c o_box.gro -p topol.top -o em_vacuum.tpr -maxwarn 1 
# mpirun -np 2 gmx_mpi mdrun -v -s em_vacuum.tpr -g em_vacuum.log -e em_vaccum.edr -c em_vacuum.gro -o em_vacuum.trr -ntomp 4 -nb gpu -gpu_id 01
# gmx_mpi energy -f em_vaccum.edr -o em_vacuum -xvg none <<< 11

# Solvate the system
# gmx_mpi solvate -cp em_vacuum.gro -cs spc216.gro -p topol.top -o o_s.gro

# Neutralize the system
# gmx_mpi grompp -f ions.mdp -r o_s.gro -maxwarn 1 -c o_s.gro -o ions.tpr
# gmx_mpi genion -s ions.tpr -conc 0.15 -pname NA -nname CL -neutral -p topol.top -o o_i.gro <<< 13

# Energy minimization with position restrains
# gmx_mpi grompp -v -f em.mdp -c o_i.gro -r o_i.gro -p topol.top -maxwarn 1 -o em.tpr 
# mpirun -np 2 gmx_mpi mdrun -v -s em.tpr -g em.log -e em.edr -c em.gro -ntomp 4 -gpu_id 0 -o em.trr

# Temperature equilibriation
# gmx_mpi grompp -f nvt.mdp -c em.gro -r em.gro -p topol.top -o nvt.tpr -po nvtout.mdp -maxwarn 1
# mpirun -np 2 gmx_mpi mdrun -v -s nvt.tpr -o nvt.trr -x nvt.xtc -cpo nvt.cpt -e nvt.edr -g nvt.log -c nvt.gro -ntomp 4 -nstlist 200 -nb gpu -bonded gpu -pme gpu -update gpu -npme 1 -gpu_id 01

# Pressure equilibriation
# gmx_mpi grompp -f npt.mdp -c nvt.gro -r nvt.gro -p topol.top -o npt.tpr -po nptout.mdp -maxwarn 1
# mpirun -np 2 gmx_mpi mdrun -v -s npt.tpr -o npt.trr -x npt.xtc -cpo npt.cpt -e npt.edr -g npt.log -c npt.gro -ntomp 4 -nstlist 200 -nb gpu -bonded gpu -pme gpu -update gpu -npme 1 -gpu_id 01 

# Production run
gmx_mpi grompp -f md.mdp -c npt.gro -r npt.gro -p topol.top -o md.tpr -po mdout.mdp -maxwarn 2   
mpirun -np 2 gmx_mpi mdrun -v -s md.tpr -o md.trr -x md.xtc -cpo md.cpt -e md.edr -g md.log -c md.gro -ntomp 4 -nstlist 200 -nb gpu -bonded gpu -pme gpu -update gpu -npme 1 -gpu_id 01
