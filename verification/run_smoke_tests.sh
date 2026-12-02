#!/usr/bin/env bash
# 运行 Octave / LAMMPS 冒烟测试
set -euo pipefail

cd "$(dirname "$0")"
source ../env.sh

echo "==> Octave"
octave-cli --quiet octave_smoke.m

echo "==> LAMMPS serial"
lmp -in lammps_smoke/in.smoke -log lammps_smoke/log.serial.lammps -screen none
grep -q "Loop time" lammps_smoke/log.serial.lammps
echo "LAMMPS_SERIAL_OK"

echo "==> LAMMPS MPI (2 ranks)"
mpirun -n 2 lmp -in lammps_smoke/in.smoke -log lammps_smoke/log.mpi.lammps -screen none
grep -q "Loop time" lammps_smoke/log.mpi.lammps
echo "LAMMPS_MPI_OK"
