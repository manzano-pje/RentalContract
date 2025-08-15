// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/RentalContract.sol";

contract InteractScript is Script {
    RentalContract public rentalContract;
    
    function run() external {
        // Carregar endereço do contrato deployado
        address contractAddress = vm.envAddress("CONTRACT_ADDRESS");
        rentalContract = RentalContract(contractAddress);
        
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Interagindo com contrato em:", contractAddress);
        console.log("Deployer:", deployer);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Exemplo de interacao completa
        demonstrateFullWorkflow();
        
        vm.stopBroadcast();
    }
    
    function demonstrateFullWorkflow() internal {
        // Criar endereços de teste
        address propertyOwner = makeAddr("propertyOwner");
        address tenant = makeAddr("tenant");
        
        console.log("\n=== Demonstracao do Fluxo Completo ===");
        
        // 1. Registrar usuarios
        console.log("\n1. Registrando usuarios...");
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        console.log("Proprietario registrado:", propertyOwner);
        
        vm.prank(tenant);
        rentalContract.registerUser();
        console.log("Locatario registrado:", tenant);
        
        // 2. Cadastrar imovel
        console.log("\n2. Cadastrando imovel...");
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Luxo",
            "Apartamento 3 quartos com vista para o mar",
            "https://example.com/luxo.jpg",
            0.02 ether, // 0.02 ETH por dia
            30 // 30 dias disponiveis
        );
        console.log("Imovel cadastrado com ID: 1");
        
        // 3. Verificar dados do imovel
        console.log("\n3. Verificando dados do imovel...");
        (
            uint256 id,
            string memory title,
            string memory description,
            string memory imageUrl,
            uint256 dailyRate,
            address owner,
            uint256 availableDays,
            uint256 createdAt,
            bool isAvailable
        ) = rentalContract.getProperty(1);
        
        console.log("ID:", id);
        console.log("Titulo:", title);
        console.log("Descricao:", description);
        console.log("Url da imagem: ", imageUrl);
        console.log("Valor diario:", dailyRate);
        console.log("Proprietario:", owner);
        console.log("Dias disponiveis:", availableDays);
        console.log("Disponivel:", isAvailable);
          
        // 5. Alugar imovel
        console.log("\n5. Alugando imovel...");
        uint256 initialBalance = tenant.balance;
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.2 ether}(1, 10);
        console.log("Imovel alugado com sucesso!");
        
        // 6. Verificar dados da locacao
        console.log("\n6. Verificando dados da locacao...");
        (
            uint256 propertyId,
            address rentalTenant,
            uint256 startDate,
            uint256 rentalDays,
            uint256 totalAmount,
            bool isActive
        ) = rentalContract.getRental(1);
        
        console.log("ID do imovel:", propertyId);
        console.log("Locatario:", rentalTenant);
        console.log("Data inicio:", startDate);
        console.log("Total de dias:", rentalDays);
        console.log("Valor total:", totalAmount);
        console.log("Ativa:", isActive);
        
        // 7. Verificar disponibilidade atualizada
        console.log("\n7. Verificando disponibilidade atualizada...");
        (,,,,,, uint256 newAvailableDays,, bool newIsAvailable) = rentalContract.getProperty(1);
        console.log("Dias disponiveis restantes:", newAvailableDays);
        console.log("Ainda disponivel:", newIsAvailable);
                
        // 10. Finalizar locacao
        console.log("\n10. Finalizando locacao...");
        vm.prank(tenant);
        rentalContract.completeRental(1);
        console.log("Locacao finalizada com sucesso!");
        
        // 11. Verificar estado final
        console.log("\n11. Verificando estado final...");
        (,,,,,, uint256 finalAvailableDays,, bool finalIsAvailable) = rentalContract.getProperty(1);
        console.log("Dias disponiveis finais:", finalAvailableDays);
        console.log("Disponivel novamente:", finalIsAvailable);
    }
}


