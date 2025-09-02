#!/usr/bin/env bash

set -xe

gmx_mpi trjconv -s md.tpr -f md.xtc -o traj_conv.xtc -pbc mol -ur compact
gmx_mpi trjconv -s md.tpr -f traj_conv.xtc -o traj_fit.xtc -fit rot+trans

gmx_mpi energy -f md.edr -o energy.xvg <<< 13
gmx_mpi rms -s md.tpr -f traj_fit.xtc -o rmsd.xvg -tu ns
gmx_mpi rmsf -s md.tpr -f traj_fit.xtc -o rmsf.xvg
gmx_mpi gyrate -s md.tpr -f traj_fit.xtc -o rog.xvg
gmx_mpi hbond -s md.tpr -f traj_fit.xtc -num hbond.xvg

mpirun -np 16 gmx_mpi cluster -s md.tpr -f traj_fit.xtc -cl clusters.pdb -g cluster.log -dist rmsd-dist.xvg -o clusters.xpm -sz cluster-size.xvg -cutoff 0.15 -method gromos -minstruct 100
