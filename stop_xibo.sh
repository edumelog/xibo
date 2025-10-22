#!/bin/bash

# Script para parar os containers do Xibo no Docker Swarm
# Autor: Script gerado automaticamente
# Data: $(date)

set -e  # Para o script se houver erro

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para imprimir mensagens coloridas
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Função para verificar se o Docker Swarm está inicializado
check_swarm() {
    if ! docker info --format '{{.Swarm.LocalNodeState}}' | grep -q "active"; then
        print_message $RED "ERRO: Docker Swarm não está inicializado!"
        print_message $YELLOW "Execute: docker swarm init"
        exit 1
    fi
}

# Função para mostrar status antes de parar
show_status() {
    print_message $BLUE "Status atual dos serviços:"
    docker stack services xibo 2>/dev/null || print_message $YELLOW "Stack 'xibo' não encontrada"
    
    print_message $BLUE "Status atual dos containers:"
    docker stack ps xibo 2>/dev/null || print_message $YELLOW "Nenhum container da stack 'xibo' encontrado"
}

# Função para parar com confirmação
stop_with_confirmation() {
    print_message $YELLOW "Deseja realmente parar todos os containers do Xibo? (s/N)"
    read -r response
    if [[ "$response" =~ ^[Ss]$ ]]; then
        return 0
    else
        print_message $BLUE "Operação cancelada pelo usuário."
        exit 0
    fi
}

# Função para parar forçadamente
stop_force() {
    print_message $BLUE "Parando stack 'xibo'..."
    docker stack rm xibo
    
    print_message $BLUE "Aguardando remoção completa..."
    
    # Aguardar até que a stack seja completamente removida
    while docker stack ls --format '{{.Name}}' | grep -q "xibo"; do
        print_message $YELLOW "Aguardando remoção da stack..."
        sleep 2
    done
    
    print_message $GREEN "Stack 'xibo' removida com sucesso!"
}

# Função para limpar volumes (opcional)
cleanup_volumes() {
    print_message $YELLOW "Deseja remover também os volumes persistentes? (s/N)"
    print_message $RED "ATENÇÃO: Isso irá apagar todos os dados do banco de dados!"
    read -r response
    if [[ "$response" =~ ^[Ss]$ ]]; then
        print_message $BLUE "Removendo volumes..."
        docker volume prune -f
        print_message $GREEN "Volumes removidos!"
    else
        print_message $BLUE "Volumes mantidos."
    fi
}

# Função principal
main() {
    print_message $BLUE "=== PARANDO CONTAINERS DO XIBO NO DOCKER SWARM ==="
    
    # Verificar Docker Swarm
    check_swarm
    
    # Mostrar status atual
    show_status
    
    # Verificar se a stack existe
    if ! docker stack ls --format '{{.Name}}' | grep -q "xibo"; then
        print_message $YELLOW "Stack 'xibo' não encontrada. Nada para parar."
        exit 0
    fi
    
    # Verificar argumentos da linha de comando
    if [ "$1" = "--force" ] || [ "$1" = "-f" ]; then
        print_message $YELLOW "Modo forçado ativado. Parando sem confirmação..."
        stop_force
    else
        stop_with_confirmation
        stop_force
    fi
    
    # Opção de limpeza de volumes
    cleanup_volumes
    
    print_message $GREEN "=== CONTAINERS DO XIBO PARADOS COM SUCESSO! ==="
    print_message $YELLOW "Para iniciar novamente: ./start_xibo.sh"
}

# Executar função principal
main "$@"
