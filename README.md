# Isaac Sim × Isaac Lab × UBTECH Walker E

UBTECH **Walker E** (연구용 플랫폼 이름은 Walker TienKung / 天工行者) 휴머노이드를
**Isaac Sim 6.2 + Isaac Lab 3.0**에서 강화학습(PPO, RSL-RL)으로 걷게 만드는 프로젝트입니다.

| 구성 | 버전 / 위치 |
|---|---|
| Isaac Sim | 6.2.0 (pip), `D:\IsaacProject\env_isaaclab` |
| Isaac Lab | v3.0.0 (source), `D:\IsaacProject\IsaacLab` |
| Python / PyTorch | 3.12 / 2.11 (CUDA 13.0) |
| 로봇 모델 | UBTECH 공식 URDF [Walker_TienKung_URDF](https://github.com/UBTECH-Robot/Walker_TienKung_URDF) (29 관절) |
| 학습 태스크 | `WalkerE-Velocity-Flat`, `WalkerE-Velocity-Rough` |

> C: 드라이브 여유 공간이 작아서 환경·캐시·데이터는 모두 `D:\IsaacProject` 아래에 둡니다.

## 폴더 구조

```
setup/
  install.ps1        전체 설치 (재실행 가능)
  env.ps1            가상환경 활성화 + 캐시 경로 설정 (. .\setup\env.ps1)
scripts/
  convert_walker_e.ps1   URDF -> USD 변환 (-View 로 Isaac Sim 창에서 로봇 확인)
  train.ps1              학습 (기본: Isaac Sim 창 표시, -Headless 로 창 없이 빠르게)
  play.ps1               학습된 정책 재생
source/walker_e_lab/     Isaac Lab 확장 패키지
  src/walker_e_lab/assets/walker_e.py          로봇(관절·액추에이터) 설정
  src/walker_e_lab/tasks/locomotion/           보행 태스크 + PPO 설정
```

## 사용법

```powershell
# 1) 최초 1회 설치
powershell -ExecutionPolicy Bypass -File setup\install.ps1

# 2) 로봇 USD 생성 (+ Isaac Sim 창에서 확인)
.\scripts\convert_walker_e.ps1 -View

# 3) 학습 (창 보면서) / 빠르게 학습
.\scripts\train.ps1
.\scripts\train.ps1 -Headless -NumEnvs 1024

# 4) 결과 보기
.\scripts\play.ps1
```

학습 로그·체크포인트는 `logs/rsl_rl/walker_e_flat/<날짜>/` 에 저장됩니다 (Git 제외).
TensorBoard: `tensorboard --logdir logs`

## 하드웨어 메모

- 개발 PC: RTX 4060 Laptop (8 GB VRAM), RAM 32 GB.
  Isaac Sim 권장 사양(VRAM 16 GB)보다 작으므로 창을 띄운 학습은 `-NumEnvs 256` 전후,
  창 없이(`-Headless`) 1024 정도가 현실적입니다.
- NVIDIA 드라이버 580.88 이상 필요.

## 참고

- 액추에이터 게인은 UBTECH [TienKung-Lab](https://github.com/UBTECH-Robot/TienKung-Lab)
  (실기 검증된 Isaac Lab 기반 보행 제어) 값을 따랐습니다.
- 보상 구성은 Isaac Lab 3.0의 Unitree H1 보행 태스크를 기반으로 Walker E 링크 이름에 맞췄습니다.
- 로봇 모델 라이선스: OpenAtom Open Hardware License 1.0 (URDF 저장소 참고). 이 저장소에는 URDF/메시를 포함하지 않고 설치 시 내려받습니다.
