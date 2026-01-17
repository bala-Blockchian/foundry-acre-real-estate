// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {RealEstate} from "../src/RealEstate.sol";
import {Escrow} from "../src/Escrow.sol";

contract DeployRealEstate is Script {
    function run() external returns (RealEstate, Escrow) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        address buyer = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
        address inspector = address(0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC);
        address lender = address(0x90F79bf6EB2c4f870365E785982E1f101E93b906);

        vm.startBroadcast(deployerPrivateKey);
        RealEstate realEstate = new RealEstate();
        console.log("Deployed Real Estate at:", address(realEstate));

        for (uint256 i = 0; i < 3; i++) {
            string memory uri = string(
                abi.encodePacked(
                    "https://ipfs.io/ipfs/QmQVcpsjrA6cr1iJjZAodYwmPekYgbnXGo4DFubJiLc2EB/", vm.toString(i + 1), ".json"
                )
            );
            realEstate.mint(uri);
            console.log("Minted property", i + 1);
        }

        Escrow escrow = new Escrow(address(realEstate), payable(vm.addr(deployerPrivateKey)), inspector, lender);
        console.log("Deployed Escrow at:", address(escrow));

        for (uint256 i = 1; i <= 3; i++) {
            realEstate.approve(address(escrow), i);
        }

        escrow.list(1, buyer, 20 ether, 10 ether);
        escrow.list(2, buyer, 15 ether, 5 ether);
        escrow.list(3, buyer, 10 ether, 5 ether);

        vm.stopBroadcast();

        console.log("Finished deployment and listing.");

        return (realEstate, escrow);
    }
}
