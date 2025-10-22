#!/bin/bash

# Script para iniciar os containers do Xibo no Docker Swarm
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

# Função para verificar se a rede externa existe
check_external_network() {
    if ! docker network ls --format '{{.Name}}' | grep -q "net_nginx_pm"; then
        print_message $YELLOW "AVISO: Rede externa 'net_nginx_pm' não encontrada!"
        print_message $BLUE "Criando rede externa..."
        docker network create --driver overlay --attachable net_nginx_pm
        print_message $GREEN "Rede 'net_nginx_pm' criada com sucesso!"
    fi
}

# Função principal
main() {
    print_message $BLUE "=== INICIANDO CONTAINERS DO XIBO NO DOCKER SWARM ==="
    
    # Verificar se estamos no diretório correto
    if [ ! -f "docker-compose.yml" ]; then
        print_message $RED "ERRO: Arquivo docker-compose.yml não encontrado!"
        print_message $YELLOW "Execute este script no diretório que contém o docker-compose.yml"
        exit 1
    fi
    
    # Verificar Docker Swarm
    check_swarm
    
    # Verificar rede externa
    check_external_network
    
    print_message $BLUE "Verificando stack existente..."
    
    # Verificar se a stack já existe
    if docker stack ls --format '{{.Name}}' | grep -q "xibo"; then
        print_message $YELLOW "Stack 'xibo' já existe. Removendo..."
        docker stack rm xibo
        print_message $BLUE "Aguardando remoção completa..."
        sleep 10
    fi
    
    print_message $BLUE "Deployando stack 'xibo'..."
    
    # Fazer deploy da stack
    docker stack deploy -c docker-compose.yml xibo
    
    print_message $GREEN "Stack 'xibo' deployada com sucesso!"
    
    print_message $BLUE "Aguardando serviços ficarem prontos..."
    sleep 5
    
    # Mostrar status dos serviços
    print_message $BLUE "Status dos serviços:"
    docker stack services xibo
    
    print_message $BLUE "Status dos containers:"
    docker stack ps xibo
    
    print_message $GREEN "=== CONTAINERS DO XIBO INICIADOS COM SUCESSO! ==="
    print_message $YELLOW "Para verificar logs: docker service logs xibo_cms-web"
    print_message $YELLOW "Para parar: ./stop_xibo.sh"
}

# Executar função principal
main "$@"
