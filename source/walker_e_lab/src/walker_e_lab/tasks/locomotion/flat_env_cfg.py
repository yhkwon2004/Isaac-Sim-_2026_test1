"""Walker E velocity tracking on flat ground (the first task to train)."""

from isaaclab.managers import RewardTermCfg as RewTerm
from isaaclab.managers import SceneEntityCfg
from isaaclab.utils import configclass

import isaaclab_tasks.core.velocity.mdp as mdp

from .rough_env_cfg import FEET, WalkerERewards, WalkerERoughEnvCfg


@configclass
class WalkerEFlatRewards(WalkerERewards):
    """Flat-ground rewards."""

    # discourages a limping / tilted gait
    air_time_variance = RewTerm(
        func=mdp.feet_air_time_variance,
        weight=-2.0,
        params={
            "sensor_cfg": SceneEntityCfg("contact_forces", body_names=FEET),
            "command_name": "base_velocity",
        },
    )


@configclass
class WalkerEFlatEnvCfg(WalkerERoughEnvCfg):
    """Walker E velocity tracking on a flat plane."""

    rewards: WalkerEFlatRewards = WalkerEFlatRewards()

    def __post_init__(self):
        super().__post_init__()

        # scene
        self.scene.terrain.terrain_type = "plane"
        self.scene.terrain.terrain_generator = None
        self.scene.height_scanner = None
        # observations
        self.observations.policy.height_scan = None
        # rewards
        self.rewards.feet_air_time.weight = 1.0
        self.rewards.feet_air_time.params["threshold"] = 0.6
        # curriculum
        self.curriculum.terrain_levels = None
