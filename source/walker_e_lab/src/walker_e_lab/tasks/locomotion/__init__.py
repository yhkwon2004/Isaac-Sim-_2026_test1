"""Walker E velocity-tracking locomotion (walk on command) environments."""

import gymnasium as gym

from . import agents

gym.register(
    id="WalkerE-Velocity-Flat",
    entry_point="isaaclab.envs:ManagerBasedRLEnv",
    disable_env_checker=True,
    kwargs={
        "env_cfg_entry_point": f"{__name__}.flat_env_cfg:WalkerEFlatEnvCfg",
        "rsl_rl_cfg_entry_point": f"{agents.__name__}.rsl_rl_ppo_cfg:WalkerEFlatPPORunnerCfg",
        "default_agent": "rsl_rl",
    },
)

gym.register(
    id="WalkerE-Velocity-Rough",
    entry_point="isaaclab.envs:ManagerBasedRLEnv",
    disable_env_checker=True,
    kwargs={
        "env_cfg_entry_point": f"{__name__}.rough_env_cfg:WalkerERoughEnvCfg",
        "rsl_rl_cfg_entry_point": f"{agents.__name__}.rsl_rl_ppo_cfg:WalkerERoughPPORunnerCfg",
        "default_agent": "rsl_rl",
    },
)
