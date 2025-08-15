// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/RentalContract.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        RentalContract rentalContract = new RentalContract();
        
        vm.stopBroadcast();
        
        console.log("RentalContract deployed at:", address(rentalContract));
    }
}


