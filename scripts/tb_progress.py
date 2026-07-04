import glob, sys, warnings
warnings.filterwarnings("ignore")
try:
    from tensorboard.backend.event_processing.event_accumulator import EventAccumulator
    f = sorted(glob.glob("/home/ubuntu/Documents/MotionLab/experiments/rfmotion/babel_curriculum/tensorboard/events*"))[-1]
    ea = EventAccumulator(f); ea.Reload()
    ep = int(ea.Scalars('epoch')[-1].value)
    ls = ea.Scalars('v/loss/train')
    pct = 100.0 * (ep + 1) / 1820
    print(f"epoch {ep+1}/1820 ({pct:.0f}%) loss={ls[-1].value:.4f} step={ls[-1].step}")
except Exception as e:
    print(f"(progress unavailable: {e})")
