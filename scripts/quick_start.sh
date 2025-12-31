#!/bin/bash

# ============================================================================
# DeepTutor Quick Start Script
# ============================================================================
# This script helps you quickly set up and run DeepTutor locally
# ============================================================================

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Project root directory
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}DeepTutor Quick Start${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# ============================================================================
# Step 1: Check Python version
# ============================================================================
echo -e "${YELLOW}[1/6] Checking Python version...${NC}"
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}Error: Python 3 is not installed${NC}"
    echo "Please install Python 3.10 or higher"
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d'.' -f1)
PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d'.' -f2)

if [ "$PYTHON_MAJOR" -lt 3 ] || ([ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 10 ]); then
    echo -e "${RED}Error: Python version $PYTHON_VERSION is too old${NC}"
    echo "Please install Python 3.10 or higher"
    exit 1
fi

echo -e "${GREEN}✓ Python $PYTHON_VERSION detected${NC}"
echo ""

# ============================================================================
# Step 2: Check virtual environment
# ============================================================================
echo -e "${YELLOW}[2/6] Checking virtual environment...${NC}"
if [[ -z "$VIRTUAL_ENV" ]] && [[ -z "$CONDA_DEFAULT_ENV" ]]; then
    echo -e "${YELLOW}Warning: No virtual environment detected${NC}"
    echo "It's recommended to use a virtual environment"
    echo ""
    echo "To create one:"
    echo "  conda create -n aitutor python=3.10"
    echo "  conda activate aitutor"
    echo ""
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    if [[ -n "$CONDA_DEFAULT_ENV" ]]; then
        echo -e "${GREEN}✓ Conda environment: $CONDA_DEFAULT_ENV${NC}"
    else
        echo -e "${GREEN}✓ Virtual environment active${NC}"
    fi
fi
echo ""

# ============================================================================
# Step 3: Check and install dependencies
# ============================================================================
echo -e "${YELLOW}[3/6] Checking dependencies...${NC}"
if [ ! -d "venv" ] && [ ! -d "$CONDA_PREFIX" ]; then
    echo -e "${YELLOW}Installing Python dependencies...${NC}"
    pip install -r requirements.txt
else
    echo -e "${GREEN}✓ Dependencies directory found${NC}"
    echo "To reinstall: pip install -r requirements.txt"
fi

# Check Node.js and npm
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}Warning: Node.js is not installed${NC}"
    echo "Node.js is required for the web interface"
    echo "Install with: conda install -c conda-forge nodejs"
    echo ""
    read -p "Continue without Node.js? (CLI only) (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
    NODE_AVAILABLE=false
else
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓ Node.js $NODE_VERSION detected${NC}"
    NODE_AVAILABLE=true
fi

if [ "$NODE_AVAILABLE" = true ]; then
    if [ ! -d "node_modules" ]; then
        echo -e "${YELLOW}Installing npm dependencies...${NC}"
        npm install
    else
        echo -e "${GREEN}✓ npm dependencies installed${NC}"
    fi
fi
echo ""

# ============================================================================
# Step 4: Check .env file
# ============================================================================
echo -e "${YELLOW}[4/6] Checking environment configuration...${NC}"
if [ ! -f ".env" ]; then
    echo -e "${RED}Warning: .env file not found${NC}"
    echo ""
    echo "Please choose a configuration option:"
    echo "  1) OpenAI API (requires API key)"
    echo "  2) Ollama (local LLM, no API key needed)"
    echo "  3) Skip (configure manually later)"
    echo ""
    read -p "Enter your choice (1-3): " -n 1 -r
    echo

    case $REPLY in
        1)
            cp .env.example .env
            echo -e "${GREEN}✓ Created .env from .env.example${NC}"
            echo ""
            echo -e "${YELLOW}IMPORTANT: Edit .env file and add your OpenAI API key${NC}"
            echo "  LLM_BINDING_API_KEY=your-api-key-here"
            echo "  EMBEDDING_BINDING_API_KEY=your-api-key-here"
            echo ""
            read -p "Press Enter after editing .env file..."
            ;;
        2)
            if [ -f ".env.ollama" ]; then
                cp .env.ollama .env
                echo -e "${GREEN}✓ Created .env from .env.ollama${NC}"
                echo ""
                echo -e "${YELLOW}IMPORTANT: Make sure Ollama is running${NC}"
                echo "  1. Install: brew install ollama (macOS) or curl -fsSL https://ollama.ai/install.sh | sh (Linux)"
                echo "  2. Download models:"
                echo "     ollama pull qwen2.5:14b"
                echo "     ollama pull nomic-embed-text"
                echo "  3. Start server: ollama serve"
                echo ""
                read -p "Press Enter after setting up Ollama..."
            else
                echo -e "${RED}Error: .env.ollama template not found${NC}"
                exit 1
            fi
            ;;
        3)
            echo -e "${YELLOW}Skipping .env configuration${NC}"
            echo "You can copy .env.example to .env and configure it later"
            ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            exit 1
            ;;
    esac
else
    echo -e "${GREEN}✓ .env file exists${NC}"

    # Check if API keys are set
    if grep -q "your-api-key-here" .env; then
        echo -e "${YELLOW}Warning: Default API keys detected in .env${NC}"
        echo "Please update your API keys before starting"
    fi
fi
echo ""

# ============================================================================
# Step 5: Check data directory
# ============================================================================
echo -e "${YELLOW}[5/6] Checking data directory...${NC}"
if [ ! -d "data" ]; then
    echo -e "${YELLOW}Creating data directory...${NC}"
    mkdir -p data/knowledge_bases
    mkdir -p data/user/{solve,question,research,co-writer,notebook,guide,logs,run_code_workspace}
    echo -e "${GREEN}✓ Data directory created${NC}"
else
    echo -e "${GREEN}✓ Data directory exists${NC}"
fi
echo ""

# ============================================================================
# Step 6: Start the application
# ============================================================================
echo -e "${YELLOW}[6/6] Ready to start DeepTutor${NC}"
echo ""
echo "Choose how to start:"
echo "  1) Web interface (Frontend + Backend)"
echo "  2) CLI interface only"
echo "  3) Exit"
echo ""
read -p "Enter your choice (1-3): " -n 1 -r
echo ""

case $REPLY in
    1)
        if [ "$NODE_AVAILABLE" = false ]; then
            echo -e "${RED}Error: Node.js is required for web interface${NC}"
            exit 1
        fi
        echo -e "${GREEN}Starting web interface...${NC}"
        echo ""
        echo -e "${BLUE}Access URLs:${NC}"
        echo "  Frontend: http://localhost:3782"
        echo "  Backend API: http://localhost:8001/docs"
        echo ""
        echo -e "${YELLOW}Press Ctrl+C to stop${NC}"
        echo ""
        python scripts/start_web.py
        ;;
    2)
        echo -e "${GREEN}Starting CLI interface...${NC}"
        python scripts/start.py
        ;;
    3)
        echo -e "${BLUE}Setup complete! Start DeepTutor later with:${NC}"
        echo "  python scripts/start_web.py (web interface)"
        echo "  python scripts/start.py (CLI)"
        exit 0
        ;;
    *)
        echo -e "${RED}Invalid choice${NC}"
        exit 1
        ;;
esac
