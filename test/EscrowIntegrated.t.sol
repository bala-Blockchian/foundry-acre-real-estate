// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {DeployRealEstate} from "../script/Deploy.s.sol";
import {RealEstate} from "../src/RealEstate.sol";
import {Escrow} from "../src/Escrow.sol";

contract EscrowIntegratedTest is Test {
    DeployRealEstate deployer;
    RealEstate realEstate;
    Escrow escrow;

    address payable seller =
        payable(
            vm.addr(
                0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
            )
        );
    address buyer = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
    address inspector = address(0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC);
    address lender = address(0x90F79bf6EB2c4f870365E785982E1f101E93b906);

    function setUp() public {
        deployer = new DeployRealEstate();
        vm.setEnv(
            "PRIVATE_KEY",
            "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
        );
        (realEstate, escrow) = deployer.run();
    }

    function testIntegratedListing() public view {
        assertTrue(escrow.isListed(1));
        assertEq(escrow.purchasePrice(1), 20 ether);
        assertEq(escrow.buyer(1), buyer);
    }

    function testFullSaleFlow() public {
        vm.deal(buyer, 20 ether);

        vm.prank(buyer);
        escrow.depositEarnest{value: 10 ether}(1);

        vm.prank(inspector);
        escrow.updateInspectionStatus(1, true);

        vm.prank(buyer);
        escrow.approveSale(1);
        vm.prank(seller);
        escrow.approveSale(1);
        vm.prank(lender);
        escrow.approveSale(1);

        vm.deal(lender, 10 ether);
        vm.prank(lender);
        (bool success, ) = address(escrow).call{value: 10 ether}("");
        require(success);

        vm.prank(seller);
        escrow.finalizeSale(1);

        assertEq(realEstate.ownerOf(1), buyer);
        assertEq(address(realEstate).balance, 0);
        assertFalse(escrow.isListed(1));
    }
}
