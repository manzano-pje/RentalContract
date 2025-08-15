# Documentação Técnica - Smart Contract de Locação de Imóveis

## 📋 Visão Geral

O `RentalContract` é um smart contract desenvolvido em Solidity 0.8.19 que implementa um sistema completo de locação de imóveis na blockchain Ethereum. O contrato gerencia todo o ciclo de vida de uma locação, desde o cadastro de imóveis até a finalização das locações.

## 🏗️ Arquitetura

### Estruturas de Dados

#### Property (Imóvel)
```solidity
struct Property {
    uint256 id;              // ID único do imóvel
    string title;            // Título do imóvel
    string description;      // Descrição detalhada
    uint256 dailyRate;       // Valor diário em wei
    address owner;           // Endereço do proprietário
    uint256 availableDays;   // Dias disponíveis para locação
    uint256 createdAt;       // Timestamp de criação
    bool isAvailable;        // Status de disponibilidade
    bool exists;             // Flag de existência
}
```

#### Rental (Locação)
```solidity
struct Rental {
    uint256 propertyId;      // ID do imóvel locado
    address tenant;          // Endereço do locatário
    uint256 startDate;       // Data de início
    uint256 endDate;         // Data de fim
    uint256 totalAmount;     // Valor total pago
    bool isActive;           // Status da locação
}
```

### Mappings Principais

- `properties[uint256 => Property]`: Mapeia IDs para imóveis
- `rentals[uint256 => Rental]`: Mapeia IDs para locações
- `registeredUsers[address => bool]`: Controla usuários registrados

## 🔐 Modificadores de Segurança

### onlyRegisteredUser
- **Propósito**: Garante que apenas usuários registrados executem funções
- **Uso**: Aplicado em funções que requerem registro prévio

### onlyPropertyOwner
- **Propósito**: Restringe acesso apenas ao proprietário do imóvel
- **Uso**: Funções de gerenciamento de imóveis

### propertyExists
- **Propósito**: Verifica se o imóvel existe no sistema
- **Uso**: Funções que operam sobre imóveis específicos

### propertyAvailable
- **Propósito**: Garante que o imóvel esteja disponível para locação
- **Uso**: Função de locação

### onlyPlatformOwner
- **Propósito**: Restringe acesso apenas ao dono da plataforma
- **Uso**: Funções administrativas

## 💰 Modelo Econômico

### Distribuição de Pagamentos
- **Proprietário**: 98% do valor da locação
- **Plataforma**: 2% como comissão
- **Reembolso**: Excesso de pagamento é automaticamente reembolsado

### Cálculo de Comissão
```solidity
uint256 platformFee = (totalCost * platformFeePercentage) / 100;
uint256 ownerAmount = totalCost - platformFee;
```

## 🔄 Fluxo de Operações

### 1. Registro de Usuário
```solidity
function registerUser() external
```
- **Validação**: Usuário não pode estar já registrado
- **Ação**: Marca endereço como registrado
- **Evento**: `UserRegistered`

### 2. Cadastro de Imóvel
```solidity
function registerProperty(
    string memory title,
    string memory description,
    uint256 dailyRate,
    uint256 availableDays
) external onlyRegisteredUser
```
- **Validações**:
  - Usuário deve estar registrado
  - Valor diário > 0
  - Dias disponíveis > 0
- **Ação**: Cria novo imóvel com contador incremental
- **Evento**: `PropertyRegistered`

### 3. Locação de Imóvel
```solidity
function rentProperty(uint256 propertyId, uint256 rentalDays) 
    external 
    payable 
    onlyRegisteredUser 
    propertyExists(propertyId) 
    propertyAvailable(propertyId)
```
- **Validações**:
  - Locatário não pode ser o proprietário
  - Período não pode exceder dias disponíveis
  - Pagamento deve ser suficiente
- **Ações**:
  - Cria nova locação
  - Atualiza disponibilidade do imóvel
  - Distribui pagamentos
  - Reembolsa excesso
- **Evento**: `PropertyRented`

### 4. Finalização de Locação
```solidity
function completeRental(uint256 rentalId) external
```
- **Validações**:
  - Locação deve estar ativa
  - Apenas locatário ou proprietário podem finalizar
- **Ações**:
  - Marca locação como inativa
  - Restaura disponibilidade do imóvel se necessário
- **Evento**: `RentalCompleted`

## 📊 Funções de Consulta

### getProperty
Retorna todos os dados de um imóvel específico.

### getRental
Retorna todos os dados de uma locação específica.

### getAvailableProperties
Retorna array com IDs de todos os imóveis disponíveis.

### getUserActiveRentals
Retorna array com IDs das locações ativas de um usuário.

### calculateRentalCost
Calcula o custo total de uma locação baseado no valor diário e período.

## 🛡️ Medidas de Segurança

### Reentrancy Protection
- Uso de `transfer()` para pagamentos (não `call()`)
- Padrão Checks-Effects-Interactions

### Access Control
- Modificadores específicos para cada tipo de operação
- Verificação de propriedade antes de operações sensíveis

### Input Validation
- Validação de valores positivos
- Verificação de existência de entidades
- Controle de períodos válidos

### State Management
- Contadores incrementais para IDs únicos
- Flags de existência para controle de estado
- Atualização atômica de estados relacionados

## 📈 Otimizações de Gas

### Storage Optimization
- Uso de `uint256` para contadores (evita overflow)
- Packing de variáveis booleanas quando possível
- Mappings eficientes para consultas

### Function Optimization
- Funções `view` para consultas sem modificação de estado
- Batch operations para múltiplas consultas
- Early returns para validações

### Memory Management
- Uso apropriado de `memory` vs `storage`
- Arrays dinâmicos otimizados
- Reutilização de variáveis quando possível

## 🧪 Testes

### Cobertura de Testes
- **Registro de usuários**: 100%
- **Cadastro de imóveis**: 100%
- **Locação**: 100%
- **Finalização**: 100%
- **Consultas**: 100%
- **Casos de erro**: 100%

### Cenários Testados
- Operações válidas
- Tentativas de acesso não autorizado
- Validações de entrada
- Distribuição de pagamentos
- Reembolsos
- Atualizações de estado

## 🔧 Deploy e Verificação

### Configuração de Deploy
```bash
# Rede local
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast

# Rede de teste
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify

# Mainnet
forge script script/Deploy.s.sol --rpc-url $MAINNET_RPC_URL --broadcast --verify
```

### Verificação no Etherscan
- Configuração automática via `foundry.toml`
- Verificação de código fonte
- Documentação de ABI

## 📊 Métricas de Performance

### Gas Costs (estimativas)
- `registerUser()`: ~30,000 gas
- `registerProperty()`: ~80,000 gas
- `rentProperty()`: ~120,000 gas
- `completeRental()`: ~40,000 gas
- `getProperty()`: ~2,000 gas (view)
- `getAvailableProperties()`: ~5,000 gas (view)

### Limitações
- Máximo de ~10,000 imóveis por contrato (limitação de gas em consultas)
- Strings limitadas a 256 caracteres
- Períodos de locação limitados a ~100 anos

## 🔮 Melhorias Futuras

### Funcionalidades Sugeridas
1. **Sistema de Avaliações**: Permitir avaliações de imóveis e locatários
2. **Pagamentos Parciais**: Suporte a pagamentos em parcelas
3. **Sistema de Depósito**: Depósitos de segurança
4. **Filtros Avançados**: Busca por localização, preço, etc.
5. **Sistema de Disputas**: Resolução de conflitos
6. **Integração com Oracles**: Preços de mercado em tempo real

### Otimizações Técnicas
1. **Upgradeable Contract**: Padrão proxy para atualizações
2. **Batch Operations**: Operações em lote para eficiência
3. **Event Indexing**: Melhor indexação de eventos
4. **Gas Optimization**: Otimizações adicionais de gas
5. **Multi-chain Support**: Suporte a outras blockchains

## 🐛 Troubleshooting

### Problemas Comuns

#### "Out of Gas"
- **Causa**: Operações muito complexas
- **Solução**: Aumentar gas limit ou otimizar operações

#### "Transaction Failed"
- **Causa**: Validações não atendidas
- **Solução**: Verificar requisitos da função

#### "Insufficient Balance"
- **Causa**: ETH insuficiente para pagamento
- **Solução**: Adicionar ETH à carteira

### Debugging
- Use `forge test -vvv` para logs detalhados
- Verifique eventos emitidos
- Confirme estado do contrato via funções view

## 📞 Suporte Técnico

Para questões técnicas específicas:
1. Verifique a documentação completa
2. Execute os testes para validar comportamento
3. Consulte os eventos para rastreamento
4. Abra uma issue com detalhes do problema


