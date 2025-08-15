// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/RentalContract.sol";

contract RentalContractTest is Test {
    RentalContract public rentalContract;
    
    address public owner;
    address public propertyOwner;
    address public tenant;
    address public user;
    
    function setUp() public {
        owner = address(this);
        propertyOwner = makeAddr("propertyOwner");
        tenant = makeAddr("tenant");
        user = makeAddr("user");
        
        rentalContract = new RentalContract();
    }
    
    // Testes de registro de usuários
    function testRegisterUser() public {
        vm.prank(user);
        rentalContract.registerUser();
        
        assertTrue(rentalContract.registeredUsers(user));
    }
    
    function testRegisterUserAlreadyRegistered() public {
        vm.prank(user);
        rentalContract.registerUser();
        
        vm.prank(user);
        vm.expectRevert("Usuario ja registrado");
        rentalContract.registerUser();
    }
    
    // Testes de registro de imóveis
    function testRegisterProperty() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether, // 0.01 ETH por dia
            30 // 30 dias disponíveis
        );
        
        (
            uint256 id,
            string memory title,
            string memory description,
            string memory imageUrl,
            uint256 dailyRate,
            address propOwner,
            uint256 availableDays,
            uint256 createdAt,
            bool isAvailable
        ) = rentalContract.getProperty(1);
        
        assertEq(id, 1);
        assertEq(title, "Apartamento Centro");
        assertEq(description, "Apartamento 2 quartos no centro da cidade");
        assertEq(imageUrl, "https://example.com/image.jpg");
        assertEq(dailyRate, 0.01 ether);
        assertEq(propOwner, propertyOwner);
        assertEq(availableDays, 30);
        assertTrue(isAvailable);
    }
    
    function testRegisterPropertyNotRegistered() public {
        vm.prank(propertyOwner);
        vm.expectRevert("Usuario nao registrado");
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
    }
    
    function testRegisterPropertyInvalidDailyRate() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        vm.expectRevert("Valor diario deve ser maior que zero");
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0,
            30
        );
    }
    
    function testRegisterPropertyInvalidAvailableDays() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        vm.expectRevert("Dias disponiveis deve ser maior que zero");
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            0
        );
    }
    
    // Testes de locação
    function testRentProperty() public {
        // Registrar usuários
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        // Registrar imóvel
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        uint256 initialBalance = propertyOwner.balance;
        
        // Alugar imóvel
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        // Verificar locação
        (
            uint256 propertyId,
            address rentalTenant,
            uint256 startDate,
            uint256 endDate,
            uint256 totalAmount,
            bool isActive
        ) = rentalContract.getRental(1);
        
        assertEq(propertyId, 1);
        assertEq(rentalTenant, tenant);
        assertEq(totalAmount, 0.3 ether);
        assertTrue(isActive);
        
        // Verificar que o proprietário recebeu 98% do valor
        assertEq(propertyOwner.balance, initialBalance + (0.3 ether * 98) / 100);
        
        // Verificar que o imóvel não está mais disponível
        (,,,,,, uint256 availableDays,, bool isAvailable) = rentalContract.getProperty(1);
        assertEq(availableDays, 0);
        assertFalse(isAvailable);
    }
    
    function testRentPropertyNotRegistered() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        vm.expectRevert("Usuario nao registrado");
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
    }
    
    function testRentPropertyByOwner() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(propertyOwner);
        vm.expectRevert("Proprietario nao pode alugar seu proprio imovel");
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
    }
    
    function testRentPropertyNotAvailable() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        // Primeira locação
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        // Tentar alugar novamente
        vm.prank(user);
        rentalContract.registerUser();
        
        vm.prank(user);
        vm.expectRevert("Imovel nao esta disponivel");
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
    }
    
    function testRentPropertyInsufficientPayment() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        vm.expectRevert("Valor insuficiente para locacao");
        rentalContract.rentProperty{value: 0.2 ether}(1, 30);
    }
    
    function testRentPropertyExceedsAvailableDays() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        vm.expectRevert("Periodo de locacao invalido");
        rentalContract.rentProperty{value: 0.4 ether}(1, 31);
    }
    
    // Testes de finalização de locação
    function testCompleteRental() public {
        // Setup
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        // Finalizar locação
        vm.prank(tenant);
        rentalContract.completeRental(1);
        
        // Verificar que a locação foi finalizada
        (,,,,, bool isActive) = rentalContract.getRental(1);
        assertFalse(isActive);
        
        // Verificar que o imóvel está disponível novamente
        (,,,,, uint256 availableDays,, bool isAvailable) = rentalContract.getProperty(1);
        assertTrue(isAvailable);
    }
    
    function testCompleteRentalByOwner() public {
        // Setup
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        // Finalizar locação pelo proprietário
        vm.prank(propertyOwner);
        rentalContract.completeRental(1);
        
        // Verificar que a locação foi finalizada
        (,,,,, bool isActive) = rentalContract.getRental(1);
        assertFalse(isActive);
    }
    
    function testCompleteRentalUnauthorized() public {
        // Setup
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        // Tentar finalizar por usuário não autorizado
        vm.prank(user);
        rentalContract.registerUser();
        
        vm.prank(user);
        vm.expectRevert("Apenas locatario ou proprietario podem finalizar a locacao");
        rentalContract.completeRental(1);
    }
    
    // Testes de atualização de disponibilidade
    function testUpdatePropertyAvailability() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(propertyOwner);
        rentalContract.updatePropertyAvailability(1, 15, true);
        
        (,,,,, uint256 availableDays,, bool isAvailable) = rentalContract.getProperty(1);
        assertEq(availableDays, 15);
        assertTrue(isAvailable);
    }
    
    function testUpdatePropertyAvailabilityToZero() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(propertyOwner);
        rentalContract.updatePropertyAvailability(1, 0, false);
        
        (,,,,, uint256 availableDays,, bool isAvailable) = rentalContract.getProperty(1);
        assertEq(availableDays, 0);
        assertFalse(isAvailable);
    }
    
    // Testes de remoção de imóvel
    function testRemoveProperty() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(propertyOwner);
        rentalContract.removeProperty(1);
        
        vm.expectRevert("Imovel nao existe");
        rentalContract.getProperty(1);
    }
    
    // Testes de comissão da plataforma
    function testPlatformFeeWithdrawal() public {
        // Setup
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        uint256 initialBalance = address(this).balance;
        uint256 platformBalance = rentalContract.getPlatformBalance();
        
        // Sacar comissões
        rentalContract.withdrawPlatformFees();
        
        assertEq(address(this).balance, initialBalance + platformBalance);
        assertEq(rentalContract.getPlatformBalance(), 0);
    }
    
    function testPlatformFeeWithdrawalUnauthorized() public {
        vm.prank(user);
        vm.expectRevert("Apenas o dono da plataforma pode executar esta acao");
        rentalContract.withdrawPlatformFees();
    }
    
    // Testes de consultas
    function testGetAvailableProperties() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Casa Jardim",
            "Casa 3 quartos com jardim",
            "https://example.com/casa.jpg",
            0.02 ether,
            15
        );
        
        uint256[] memory availableProperties = rentalContract.getAvailableProperties();
        assertEq(availableProperties.length, 2);
        assertEq(availableProperties[0], 1);
        assertEq(availableProperties[1], 2);
    }
    
    function testCalculateRentalCost() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        uint256 cost = rentalContract.calculateRentalCost(1, 10);
        assertEq(cost, 0.1 ether);
    }
    
    function testGetUserActiveRentals() public {
        // Setup
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.3 ether}(1, 30);
        
        uint256[] memory activeRentals = rentalContract.getUserActiveRentals(tenant);
        assertEq(activeRentals.length, 1);
        assertEq(activeRentals[0], 1);
    }
    
    function testGetPlatformStats() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        (
            uint256 totalProperties,
            uint256 totalRentals,
            uint256 totalUsers,
            uint256 platformBalance
        ) = rentalContract.getPlatformStats();
        
        assertEq(totalProperties, 1);
        assertEq(totalRentals, 0);
        assertEq(platformBalance, 0);
    }
    
    // Teste de reembolso de excesso
    function testRentPropertyWithExcessPayment() public {
        vm.prank(propertyOwner);
        rentalContract.registerUser();
        
        vm.prank(tenant);
        rentalContract.registerUser();
        
        vm.prank(propertyOwner);
        rentalContract.registerProperty(
            "Apartamento Centro",
            "Apartamento 2 quartos no centro da cidade",
            "https://example.com/image.jpg",
            0.01 ether,
            30
        );
        
        uint256 initialBalance = tenant.balance;
        
        vm.prank(tenant);
        rentalContract.rentProperty{value: 0.4 ether}(1, 30);
        
        // Verificar que o excesso foi reembolsado
        assertEq(tenant.balance, initialBalance - 0.3 ether);
    }
}


