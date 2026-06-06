#!/bin/bash
# =============================================================
#  신장내과 AI 팀 - tmux 세션 시작 스크립트
#  매일 업무 시작 시 실행
# =============================================================

SESSION="nephro"
BASE_DIR="$HOME/nephro-ai"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# API 키 로드
source "$HOME/.bashrc" 2>/dev/null || true

if [ -z "$ANTHROPIC_API_KEY" ]; then
  echo -e "${RED}ANTHROPIC_API_KEY가 설정되지 않았습니다.${NC}"
  echo "install.sh를 먼저 실행하거나 ~/.bashrc에 API 키를 추가하세요."
  exit 1
fi

# 기존 세션 종료
if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo -e "${YELLOW}기존 AI 팀 세션을 종료합니다...${NC}"
  tmux kill-session -t "$SESSION"
fi

echo -e "${CYAN}${BOLD}신장내과 AI 팀을 시작합니다...${NC}"
echo ""

# ── 세션 생성 (pane 0: 준혁 팀장) ────────────────────────
tmux new-session -d -s "$SESSION" -x 240 -y 60

# ── pane 분할 (총 7개) ───────────────────────────────────
# 상단 좌: 준혁(0), 우: 민준(1)
tmux split-window -t "$SESSION:0.0" -h

# 좌측 세로 분할: 준혁(0) → 지훈(2)
tmux split-window -t "$SESSION:0.0" -v

# 우측 세로 분할: 민준(1) → 수아(3)
tmux split-window -t "$SESSION:0.1" -v

# 하단 좌 분할: 지훈(2) → 서연(4)
tmux split-window -t "$SESSION:0.2" -v

# 하단 우 분할: 수아(3) → 태양(5)
tmux split-window -t "$SESSION:0.3" -v

# 하단 분할: 태양(5) → 하은(6)
tmux split-window -t "$SESSION:0.5" -h

# 레이아웃 정렬
tmux select-layout -t "$SESSION" tiled

# ── 각 pane에 Claude 실행 ─────────────────────────────────
declare -A AGENTS
AGENTS[0]="junhyeok"
AGENTS[1]="minjun"
AGENTS[2]="jihun"
AGENTS[3]="sua"
AGENTS[4]="seoyeon"
AGENTS[5]="taeyang"
AGENTS[6]="haeun"

declare -A LABELS
LABELS[0]="준혁 👑 팀장"
LABELS[1]="민준 📚 논문 리서처"
LABELS[2]="지훈 🎓 강의록 작성가"
LABELS[3]="수아 📊 통계 분석가"
LABELS[4]="서연 🔬 임상 리뷰어"
LABELS[5]="태양 ✏️  글쓰기 편집가"
LABELS[6]="하은 💡 아이디어 뱅크"

for i in "${!AGENTS[@]}"; do
  agent="${AGENTS[$i]}"
  label="${LABELS[$i]}"
  agent_dir="$BASE_DIR/$agent"

  # pane 이름 설정
  tmux send-keys -t "$SESSION:0.$i" \
    "printf '\\033]2;${label}\\033\\\\'" Enter

  # Claude 실행
  tmux send-keys -t "$SESSION:0.$i" \
    "cd '$agent_dir' && echo '=== ${label} ===' && claude --dangerously-skip-permissions" Enter

  sleep 0.3
done

# 팀장 pane으로 포커스
tmux select-pane -t "$SESSION:0.0"

echo -e "${GREEN}${BOLD}"
echo "╔══════════════════════════════════════════╗"
echo "║  신장내과 AI 팀 준비 완료!               ║"
echo "╠══════════════════════════════════════════╣"
echo "║  Pane 0: 준혁 (팀장)                    ║"
echo "║  Pane 1: 민준 (논문 리서처)              ║"
echo "║  Pane 2: 지훈 (강의록 작성가)            ║"
echo "║  Pane 3: 수아 (통계 분석가)              ║"
echo "║  Pane 4: 서연 (임상 리뷰어)              ║"
echo "║  Pane 5: 태양 (글쓰기 편집가)            ║"
echo "║  Pane 6: 하은 (아이디어 뱅크)            ║"
echo "╚══════════════════════════════════════════╝"
echo -e "${NC}"

# tmux 세션 연결
tmux attach-session -t "$SESSION"
