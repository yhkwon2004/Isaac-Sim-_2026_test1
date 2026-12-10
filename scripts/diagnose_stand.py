"""Diagnostic: spawn Walker E with zero actions (hold the default pose) and print what happens.

Shows the pelvis height and lowest body over time so spawn height, gains and termination
thresholds can be sanity-checked before training.

    python scripts/diagnose_stand.py --task WalkerE-Velocity-Flat --num_envs 4 [--viz kit]
"""

import warp as wp

wp.config.enable_backward = False

import argparse  # noqa: E402
import sys  # noqa: E402

import gymnasium as gym  # noqa: E402
import torch  # noqa: E402

from isaaclab.app import add_launcher_args, launch_simulation  # noqa: E402

import isaaclab_tasks  # noqa: E402,F401
from isaaclab_tasks.utils import resolve_task_config, setup_preset_cli  # noqa: E402

import walker_e_lab.tasks  # noqa: E402,F401

parser = argparse.ArgumentParser()
parser.add_argument("--task", default="WalkerE-Velocity-Flat")
parser.add_argument("--num_envs", type=int, default=4)
parser.add_argument("--steps", type=int, default=150)
add_launcher_args(parser)
parser.set_defaults(device=None)
args, hydra_args = setup_preset_cli(parser, sys.argv[1:])
sys.argv = [sys.argv[0]] + hydra_args

env_cfg, _ = resolve_task_config(args.task, "")
env_cfg.scene.num_envs = args.num_envs
# observe only: no early terminations, no random pushes / joint resets
for name in list(env_cfg.terminations.__dict__):
    if name != "time_out":
        setattr(env_cfg.terminations, name, None)
env_cfg.events.push_robot = None
env_cfg.events.reset_base.params["velocity_range"] = {}
env_cfg.commands.base_velocity.ranges.lin_vel_x = (0.0, 0.0)
env_cfg.commands.base_velocity.ranges.ang_vel_z = (0.0, 0.0)
args.device = env_cfg.sim.device

with launch_simulation(env_cfg, args):
    env = gym.make(args.task, cfg=env_cfg)
    env.reset()
    robot = env.unwrapped.scene["robot"]
    names = robot.body_names
    print("[DIAG] root body:", names[0], "| bodies:", len(names), "| joints:", len(robot.joint_names))
    actions = torch.zeros(env.action_space.shape, device=env.unwrapped.device)
    dt = env.unwrapped.step_dt
    leg_ids = [k for k, n in enumerate(robot.joint_names) if n.endswith("_l_joint") and n.split("_")[0] in ("hip", "knee", "ankle")]
    print("[DIAG] masses (kg): total", float(robot.data.default_mass.torch[0].sum()))
    for i in range(args.steps):
        with torch.inference_mode():
            env.step(actions)
        if i % 10 == 0 or i < 5:
            root_z = robot.data.root_pos_w.torch[:, 2]
            body_z = robot.data.body_pos_w.torch[0, :, 2]
            low = int(torch.argmin(body_z))
            jp = robot.data.joint_pos.torch[0]
            jt = robot.data.joint_pos_target.torch[0]
            grav = robot.data.projected_gravity_b.torch[0]
            legs = "  ".join(
                f"{robot.joint_names[k].replace('_joint', '')}={jp[k]:+.2f}/{jt[k]:+.2f}" for k in leg_ids
            )
            print(
                f"[DIAG] t={i * dt:5.2f}s pelvis_z={root_z.mean():.3f} (min {root_z.min():.3f})"
                f" lowest_body={names[low]}@{body_z[low]:.3f} grav_b=({grav[0]:+.2f},{grav[1]:+.2f},{grav[2]:+.2f})"
            )
            print(f"         pos/target: {legs}")
    env.close()
