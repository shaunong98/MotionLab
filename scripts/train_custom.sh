source activate
conda activate rfmotion

export CUDA_VISIBLE_DEVICES='0'
cd ..
rm -f ./nohup.out
# Foreground (debug-friendly) run; switch to the nohup line for a detached long run.
# python -m train --cfg configs/config_rfmotion_custom.yaml --cfg_assets configs/assets.yaml --nodebug
nohup python -m train --cfg configs/config_rfmotion_custom.yaml --cfg_assets configs/assets.yaml --nodebug
