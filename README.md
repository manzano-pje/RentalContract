# Smart Contract - Sistema de Locação de Imóveis

Este projeto implementa um smart contract em Solidity para gerenciamento de locação de imóveis, desenvolvido com Foundry.

## 📋 Funcionalidades

### 👤 Proprietário
- **Cadastrar imóveis**: Apenas proprietários registrados podem cadastrar imóveis
- **Receber pagamentos**: Recebe 98% do valor da locação
- **Gerenciar disponibilidade**: Pode atualizar dias disponíveis ou remover imóveis
- **Finalizar locações**: Pode finalizar locações ativas

### 🏠 Imóvel
Cada imóvel contém:
- **ID único**: Identificador do imóvel
- **Título**: Nome do imóvel
- **Descrição**: Detalhes do imóvel
- **Valor diário**: Preço por dia em wei
- **Proprietário**: Endereço do dono
- **Dias disponíveis**: Quantidade de dias para locação
- **Data de cadastro**: Timestamp de criação
- **Disponibilidade**: Status de disponibilidade

### 📅 Locação
Regras de locação:
- **Usuário logado**: Locatário deve estar registrado
- **Não auto-locação**: Proprietário não pode alugar seu próprio imóvel
- **Período válido**: Não pode exceder dias disponíveis
- **Disponibilidade**: Imóvel deve estar disponível
- **Pagamento correto**: Valor deve ser igual ou maior ao calculado

Dados da locação:
- **ID do imóvel**: Referência ao imóvel locado
- **Endereço do locatário**: Quem está alugando
- **Período locado**: Data início e fim
- **Valor locado**: Valor total pago
- **Status**: Se está ativa ou não

### 👥 Locatário
- **Registro obrigatório**: Deve estar logado para transações
- **Visualização**: Pode ver todos os imóveis disponíveis
- **Locação**: Pode alugar imóveis disponíveis
- **Histórico**: Pode ver suas locações ativas

### 🏢 Plataforma
- **Comissão**: Recebe 2% do valor do aluguel
- **Gestão**: Dono da plataforma pode sacar comissões
- **Estatísticas**: Acesso a dados da plataforma

## 🚀 Instalação e Configuração

### Pré-requisitos
- [Foundry](https://getfoundry.sh/) instalado
- Node.js (opcional, para scripts adicionais)

### Configuração
1. Clone o repositório
2. Instale as dependências:
```bash
forge install
```

3. Configure as variáveis de ambiente:
```bash
cp .env.example .env
```

4. Edite o arquivo `.env` com suas configurações:
```env
PRIVATE_KEY=sua_chave_privada_aqui
MAINNET_RPC_URL=sua_url_rpc_mainnet
SEPOLIA_RPC_URL=sua_url_rpc_sepolia
ETHERSCAN_API_KEY=sua_chave_api_etherscan
```

## 🧪 Testes

Execute todos os testes:
```bash
forge test
```

Execute testes com logs detalhados:
```bash
forge test -vv
```

Execute testes específicos:
```bash
forge test --match-test testRentProperty
```

## 📦 Deploy

### Deploy em rede local (Anvil):
```bash
# Iniciar anvil
anvil

# Em outro terminal, fazer deploy
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

### Deploy em rede de teste (Sepolia):
```bash
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

### Deploy em mainnet:
```bash
forge script script/Deploy.s.sol --rpc-url $MAINNET_RPC_URL --broadcast --verify
```

## 📖 Uso do Smart Contract

### 1. Registro de Usuário
```solidity
// Qualquer endereço pode se registrar
rentalContract.registerUser();
```

### 2. Cadastro de Imóvel
```solidity
// Apenas usuários registrados podem cadastrar imóveis
rentalContract.registerProperty(
    "Apartamento Centro",
    "Apartamento 2 quartos no centro da cidade",
    0.01 ether, // 0.01 ETH por dia
    30 // 30 dias disponíveis
);
```

### 3. Locação de Imóvel
```solidity
// Alugar imóvel por 10 dias
rentalContract.rentProperty{value: 0.1 ether}(1, 10);
```

### 4. Finalizar Locação
```solidity
// Locatário ou proprietário podem finalizar
rentalContract.completeRental(1);
```

### 5. Consultas
```solidity
// Obter informações do imóvel
(uint256 id, string title, ...) = rentalContract.getProperty(1);

// Obter informações da locação
(uint256 propertyId, address tenant, ...) = rentalContract.getRental(1);

// Calcular custo da locação
uint256 cost = rentalContract.calculateRentalCost(1, 10);

// Listar imóveis disponíveis
uint256[] memory available = rentalContract.getAvailableProperties();
```

## 🔧 Funções Principais

### Funções de Usuário
- `registerUser()` - Registra novo usuário
- `isUserRegistered(address user)` - Verifica se usuário está registrado

### Funções de Imóvel
- `registerProperty(string title, string description, uint256 dailyRate, uint256 availableDays)` - Cadastra imóvel
- `getProperty(uint256 propertyId)` - Retorna dados do imóvel
- `updatePropertyAvailability(uint256 propertyId, uint256 availableDays)` - Atualiza disponibilidade
- `removeProperty(uint256 propertyId)` - Remove imóvel
- `getAvailableProperties()` - Lista imóveis disponíveis

### Funções de Locação
- `rentProperty(uint256 propertyId, uint256 rentalDays)` - Aluga imóvel
- `getRental(uint256 rentalId)` - Retorna dados da locação
- `completeRental(uint256 rentalId)` - Finaliza locação
- `getUserActiveRentals(address user)` - Lista locações ativas do usuário
- `calculateRentalCost(uint256 propertyId, uint256 rentalDays)` - Calcula custo

### Funções da Plataforma
- `withdrawPlatformFees()` - Saca comissões (apenas dono)
- `getPlatformBalance()` - Retorna saldo da plataforma
- `getPlatformStats()` - Retorna estatísticas

## 🛡️ Segurança

### Modificadores de Acesso
- `onlyRegisteredUser` - Apenas usuários registrados
- `onlyPropertyOwner` - Apenas proprietário do imóvel
- `propertyExists` - Imóvel deve existir
- `propertyAvailable` - Imóvel deve estar disponível
- `onlyPlatformOwner` - Apenas dono da plataforma

### Validações
- Valores devem ser maiores que zero
- Períodos de locação não podem exceder disponibilidade
- Pagamentos devem ser suficientes
- Proprietários não podem alugar seus próprios imóveis

## 📊 Eventos

O contrato emite eventos para rastreamento:
- `UserRegistered(address user)` - Usuário registrado
- `PropertyRegistered(uint256 propertyId, address owner, string title)` - Imóvel cadastrado
- `PropertyRented(uint256 rentalId, uint256 propertyId, address tenant)` - Imóvel alugado
- `RentalCompleted(uint256 rentalId, uint256 propertyId)` - Locação finalizada
- `PlatformFeeWithdrawn(address platformOwner, uint256 amount)` - Comissão sacada

## 💰 Modelo Econômico

- **Proprietário**: Recebe 98% do valor da locação
- **Plataforma**: Recebe 2% como comissão
- **Reembolso**: Excesso de pagamento é reembolsado automaticamente

## 🔄 Fluxo de Locação

1. **Registro**: Usuário se registra na plataforma
2. **Cadastro**: Proprietário cadastra imóvel
3. **Busca**: Locatário visualiza imóveis disponíveis
4. **Cálculo**: Locatário calcula custo da locação
5. **Pagamento**: Locatário paga e aluga imóvel
6. **Distribuição**: Valor é distribuído (98% proprietário, 2% plataforma)
7. **Finalização**: Locação é finalizada por qualquer parte

## 🐛 Troubleshooting

### Erros Comuns
- **"Usuario nao registrado"**: Execute `registerUser()` primeiro
- **"Imovel nao existe"**: Verifique se o ID do imóvel está correto
- **"Imovel nao esta disponivel"**: Imóvel já foi alugado ou removido
- **"Valor insuficiente para locacao"**: Envie ETH suficiente para cobrir o custo

### Verificações
- Sempre verifique se o usuário está registrado antes de operações
- Confirme se o imóvel existe e está disponível
- Calcule o custo antes de fazer o pagamento
- Verifique se tem ETH suficiente na carteira

## 📝 Licença

MIT License - veja o arquivo LICENSE para detalhes.

## 🤝 Contribuição

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📞 Suporte

Para dúvidas ou suporte, abra uma issue no repositório.


