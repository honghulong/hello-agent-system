ifeq ($(OS),Windows_NT)
PY := .venv\Scripts\python.exe
PIP := .venv\Scripts\pip.exe
PYTHON ?= python
else
PY := .venv/bin/python
PIP := .venv/bin/pip
PYTHON ?= python3
endif

.PHONY: setup test test-solutions lesson check-env chat progress viewer check-links

setup:            ## 创建虚拟环境并安装依赖
	$(PYTHON) -m venv .venv
	$(PIP) install -q -e ".[dev]"
ifeq ($(OS),Windows_NT)
	@if not exist .env copy .env.example .env
else
	@test -f .env || cp .env.example .env
endif
	@echo "Setup complete. Fill in model endpoint and key in .env, then run: make check-env"

check-env:        ## 检查模型连通性
	$(PY) -m agentkit.check

test:             ## 跑框架测试 + 你的练习（练习没写完会失败，这是正常的）
	$(PY) -m pytest

test-solutions:   ## 用参考答案跑所有练习测试（CI 用）
ifeq ($(OS),Windows_NT)
	@set AGENTKIT_SOLUTION=1&& $(PY) -m pytest
else
	AGENTKIT_SOLUTION=1 $(PY) -m pytest
endif

lesson:           ## 跑某一课的练习测试：make lesson N=02
	$(PY) -m pytest lessons/$(N)_*

chat:             ## 交互式体验一个带追踪显示的 Agent
	$(PY) -m agentkit.chat

progress:         ## 查看学习进度看板
	$(PY) scripts/progress.py

viewer:           ## 把追踪渲染成 HTML：make viewer T=runs/traces.jsonl
	$(PY) -m agentkit.viewer $(T) -o trace.html

check-links:      ## 检查所有 Markdown 的相对链接与锚点
	$(PY) scripts/check_links.py
