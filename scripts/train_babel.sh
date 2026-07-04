#!/usr/bin/env bash
# BABEL curriculum-complete training: text + in-betweening + trajectory/hint (no editing/style).
# ~1820 epochs, bf16, batch 64 on one RTX 3090 -> ~3.5 days. Checkpoints every 50 epochs.
source activate
conda activate rfmotion

export CUDA_VISIBLE_DEVICES=0
export PYTHONWARNINGS=ignore
export TOKENIZERS_PARALLELISM=true
cd "$(dirname "$0")/.."

python -m train --cfg configs/config_rfmotion_full.yaml \
                --cfg_assets configs/assets.yaml --nodebug
