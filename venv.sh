#!/bin/zsh

# Python 虚拟环境管理工具
# 功能：创建/激活/删除集中管理的虚拟环境
# 目录：所有环境统一存放在 ~/.venvs 下

VENVS_DIR="$HOME/.venvs"

# 创建虚拟环境目录
[[ -d "$VENVS_DIR" ]] || mkdir -p "$VENVS_DIR"

# 创建虚拟环境函数
mkvenv() {
    if [[ -z "$1" ]]; then
        echo "❌ 错误：请提供虚拟环境名称"
        echo "用法: mkvenv <环境名称>"
        return 1
    fi

    local env_name="$1"
    local env_path="$VENVS_DIR/$env_name"

    # 检查环境是否已存在
    if [[ -d "$env_path" ]]; then
        echo "⚠️ 警告：虚拟环境 '$env_name' 已存在 ($env_path)"
        return 1
    fi

    # 检查 Python 是否可用
    if ! command -v python3 &>/dev/null; then
        echo "❌ 错误：未找到 python3 命令，请确保 Python 3 已安装"
        return 1
    fi

    # 创建虚拟环境
    echo "🛠️  正在创建虚拟环境: $env_name"
    echo "📂 路径: $env_path"

    if python3 -m venv --upgrade-deps "$env_path"; then
        echo "✅ 虚拟环境创建成功!"
        echo ""
        echo "> 激活命令:"
        echo "   workon $env_name"
        echo ""
        echo "💡 提示: 添加到 ~/.zshrc 可快速访问:"
        echo "   alias go-$env_name='workon $env_name'"
    else
        echo "❌ 创建失败，请检查错误信息"
        return 1
    fi
}


# 激活虚拟环境函数
workon() {
    if [[ -z "$1" ]]; then
        echo "❌ 错误：请提供虚拟环境名称"
        echo "用法: workon <环境名称>"
        echo "列出所有环境: workon --list 或 lsvenv"
        return 1
    fi

    if [[ "$1" == "--list" || "$1" == "-l" ]]; then
        lsvenv
        return 0
    fi

    local env_name="$1"
    local env_path="$VENVS_DIR/$env_name"

    if [[ ! -d "$env_path" ]]; then
        echo "❌ 错误：虚拟环境 '$env_name' 不存在"
        echo "使用 'mkvenv $env_name' 创建新环境"
        return 1
    fi

    echo "🔌 激活虚拟环境: $env_name"
    source "$env_path/bin/activate"
}

# 进入虚拟环境所在目录
function cdvenv() {
    if [[ -z "$1" ]]; then
        echo "❌ 错误：请提供虚拟环境名称"
        echo "用法: cdvenv <环境名称>"
        return 1
    fi

    local env_name="$1"
    local env_path="$VENVS_DIR/$env_name"

    if [[ ! -d "$env_path" ]]; then
        echo "❌ 错误：虚拟环境 '$env_name' 不存在"
        return 1
    fi
    cd "$env_path" && pwd
}

# 列出虚拟环境
lsvenv() {
    echo "📦 可用的虚拟环境:"
    if [[ -d "$VENVS_DIR" && -n "$(ls -A "$VENVS_DIR")" ]]; then
        ls -1 "$VENVS_DIR" | while read -r env; do
            echo "  - $env"
        done
    else
        echo "  (无虚拟环境)"
    fi
}

# 退出虚拟环境 (安全版)
workout() {
    if typeset -f deactivate > /dev/null; then
        deactivate
        echo "🔌 已退出虚拟环境"
    else
        echo "⚠️ 当前没有激活的虚拟环境"
    fi
}

# 删除虚拟环境函数
rmvenv() {
    if [[ -z "$1" ]]; then
        echo "❌ 错误：请提供虚拟环境名称"
        echo "用法: rmvenv <环境名称>"
        return 1
    fi

    local env_name="$1"
    local env_path="$VENVS_DIR/$env_name"

    if [[ ! -d "$env_path" ]]; then
        echo "❌ 错误：虚拟环境 '$env_name' 不存在"
        return 1
    fi

    echo "⚠️  即将永久删除虚拟环境: $env_name"
    echo "�� 路径: $env_path"
    read -rq "?确认删除？(y/N): " confirm
    echo ""  # 换行

    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        rm -rf "$env_path"
        echo "✅ 虚拟环境 '$env_name' 已删除"
    else
        echo "❎ 取消删除操作"
    fi
}

# 显示帮助信息
venv-help() {
    echo "�🐍 Python 虚拟环境管理工具 (venv)"
    echo ""
    echo "用法:"
    echo "  mkvenv <名称>   创建新的虚拟环境"
    echo "  workon <名称>   激活虚拟环境"
    echo "  workon --list   列出所有环境"
    echo "  lsvenv          列出所有环境"
    echo "  cdvenv <名称>   进入虚拟环境目录"
    echo "  workout         退出当前虚拟环境"
    echo "  rmvenv <名称>   删除虚拟环境"
    echo "  venv-help       显示帮助信息"
    echo ""
    echo "示例:"
    echo "  mkvenv myproject   # 创建环境"
    echo "  workon myproject   # 激活环境"
    echo "  workout            # 退出环境"
    echo "  rmvenv myproject   # 删除环境"
    echo ""
    echo "环境目录: $VENVS_DIR"
}

# Zsh 自动补全
_venv_zsh_completion() {
    # shellcheck disable=SC2034
    local state line context
    # shellcheck disable=SC2034
    typeset -A opt_args

    # 获取所有可用环境名称
    local envs=()
    if [[ -d "$VENVS_DIR" ]]; then
        # shellcheck disable=SC2296
        envs=("${(@f)$(ls -1 "$VENVS_DIR" 2>/dev/null)}")
    fi

    _arguments -C \
        '1: :->commands' \
        '*:: :->args'

    case $state in
        commands)
            # 列出所有可用命令（包含所有函数）
            # shellcheck disable=SC2034
            local commands=(
                mkvenv:'创建新的虚拟环境'
                workon:'激活虚拟环境'
                lsvenv:'列出所有虚拟环境'
                cdvenv:'进入虚拟环境目录'
                workout:'退出当前虚拟环境'
                rmvenv:'删除虚拟环境'
                venv-help:'显示帮助信息'
            )
            _describe 'command' commands
            ;;
        args)
            # shellcheck disable=SC2154
            case $words[1] in
                workon|rmvenv|cdvenv)
                    # 为这些命令提供环境名称补全
                    if [[ ${#envs} -gt 0 ]]; then
                        _describe 'environments' envs
                    else
                        _message "无可用虚拟环境"
                    fi
                    ;;
                mkvenv)
                    # 为 mkvenv 提供环境名称补全（可选）
                    _message "请输入新环境名称"
                    ;;
            esac
            ;;
    esac
}

# 注册自动补全
compdef _venv_zsh_completion mkvenv workon rmvenv lsvenv cdvenv workout venv-help

# 导出函数 (Zsh 方式)
functions_to_export=(mkvenv workon lsvenv cdvenv workout rmvenv venv-help)
# shellcheck disable=SC2128
for func in $functions_to_export; do
    autoload -Uz $func
done
