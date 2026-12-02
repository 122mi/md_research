#!/usr/bin/env bash
# md_research 验证工具环境
#
# 用法:
#   source /data/users/lmj/md_research/env.sh
#
# 之后可直接使用:
#   octave-cli        Octave 9.4.0 (无 GUI)
#   lmp               LAMMPS 2024.08.29 (MPICH 4.3.2)
#   mpirun -n 4 lmp   MPI 并行运行

export MD_RESEARCH_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export MD_MINIFORGE="$MD_RESEARCH_ROOT/env/miniforge3"
export MD_ENV_OCTAVE="$MD_RESEARCH_ROOT/env/octave"
export MD_ENV_LAMMPS="$MD_RESEARCH_ROOT/env/lammps"
export MD_ENV_PDF="$MD_RESEARCH_ROOT/env/pdf-tools"

# 项目专用 conda 配置（只用 conda-forge，避免误用 Anaconda defaults 通道）
export CONDARC="$MD_RESEARCH_ROOT/env/condarc"

# 加载 conda activate
source "$MD_MINIFORGE/etc/profile.d/conda.sh"

# 两个环境的 bin 都加入 PATH，Octave / LAMMPS 可直接调用，
# 不激活环境也能运行（conda 包自带 RPATH）。
export PATH="$MD_ENV_LAMMPS/bin:$MD_ENV_OCTAVE/bin:$MD_MINIFORGE/bin:$PATH"

# Optional Poppler environment for searching text-based PDFs.
if [[ -x "$MD_ENV_PDF/bin/pdftotext" ]]; then
  export PATH="$MD_ENV_PDF/bin:$PATH"
fi

# Optional MinerU cloud API CLI, installed locally with a pinned npm lockfile.
if [[ -x "$MD_RESEARCH_ROOT/tools/mineru-open-api/node_modules/.bin/mineru-open-api" ]]; then
  export PATH="$MD_RESEARCH_ROOT/tools/mineru-open-api/node_modules/.bin:$PATH"
fi

# conda-forge 的 Octave 9.4.0 打包时把 OCTAVE_HOME 写死成了构建占位路径，
# 必须显式指向安装目录，否则加载不到核心 .m 函数。
export OCTAVE_HOME="$MD_ENV_OCTAVE"

# 如需完整 conda 环境（Python 包、环境变量等），激活对应环境：
md_octave() { conda activate "$MD_ENV_OCTAVE"; }
md_lammps() { conda activate "$MD_ENV_LAMMPS"; }
md_deactivate() { conda deactivate; }

# 联网安装/更新时可选开启代理。
# 2026-11-18 起本机可直连 conda-forge / GitHub / PyPI，一般无需代理；
# 原来的 127.0.0.1:7890 已无监听，因此不再提供默认值。
# 用法：MD_PROXY=http://127.0.0.1:<PORT> md_proxy_on
md_proxy_on() {
  if [[ -z "${MD_PROXY:-}" ]]; then
    echo "md_proxy_on: 请先指定代理，例如 MD_PROXY=http://127.0.0.1:8888 md_proxy_on" >&2
    return 1
  fi
  export http_proxy="$MD_PROXY"
  export https_proxy="$http_proxy"
  export HTTP_PROXY="$http_proxy"
  export HTTPS_PROXY="$http_proxy"
}
md_proxy_off() {
  unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
}
