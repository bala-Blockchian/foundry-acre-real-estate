// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {RealEstate} from "../src/RealEstate.sol";
import {Escrow} from "../src/Escrow.sol";

contract EscrowTest is Test {
    RealEstate realEstate;
    Escrow escrow;

    address payable public seller = payable(address(1));
    address public buyer = address(2);
    address public inspector = address(3);
    address public lender = address(4);

    uint256 public constant NFT_ID = 1;
    uint256 public constant PURCHASE_PRICE = 10 ether;
    uint256 public constant ESCROW_AMOUNT = 5 ether;

    function setUp() public {
        realEstate = new RealEstate();
        escrow = new Escrow(address(realEstate), seller, inspector, lender);

        vm.prank(seller);
        realEstate.mint("https://ipfs.io/ipfs/QmTudSYeM7mz3PkYEWXWqPjomRPHogcMFSq7XAvsvsgAPS");

        vm.prank(seller);
        realEstate.approve(address(escrow), NFT_ID);

        vm.prank(seller);
        escrow.list(NFT_ID, buyer, PURCHASE_PRICE, ESCROW_AMOUNT);
    }

    function testDeployment() public view {
        assertEq(escrow.nftAddress(), address(realEstate));
        assertEq(escrow.seller(), seller);
        assertEq(escrow.inspector(), inspector);
        assertEq(escrow.lender(), lender);
    }

    function testListing() public view {
        assertTrue(escrow.isListed(NFT_ID));

        assertEq(escrow.buyer(NFT_ID), buyer);
        assertEq(escrow.purchasePrice(NFT_ID), PURCHASE_PRICE);
        assertEq(escrow.escrowAmount(NFT_ID), ESCROW_AMOUNT);
        assertEq(realEstate.ownerOf(NFT_ID), address(escrow));
    }

    function testDeposits() public {
        vm.deal(buyer, 10 ether);
        vm.prank(buyer);
        escrow.depositEarnest{value: ESCROW_AMOUNT}(NFT_ID);

        assertEq(escrow.getBalance(), ESCROW_AMOUNT);
    }

    function testInspection() public {
        vm.prank(inspector);
        escrow.updateInspectionStatus(NFT_ID, true);

        assertTrue(escrow.inspectionPassed(NFT_ID));
    }

    function testApproval() public {
        vm.prank(buyer);
        escrow.approveSale(NFT_ID);

        vm.prank(seller);
        escrow.approveSale(NFT_ID);

        vm.prank(lender);
        escrow.approveSale(NFT_ID);

        assertTrue(escrow.approval(NFT_ID, buyer));
        assertTrue(escrow.approval(NFT_ID, seller));
        assertTrue(escrow.approval(NFT_ID, lender));
    }

    function testFinalizeSale() public {
        vm.deal(buyer, 10 ether);
        vm.prank(buyer);
        escrow.depositEarnest{value: ESCROW_AMOUNT}(NFT_ID);

        vm.prank(inspector);
        escrow.updateInspectionStatus(NFT_ID, true);

        vm.prank(buyer);
        escrow.approveSale(NFT_ID);
        vm.prank(seller);
        escrow.approveSale(NFT_ID);
        vm.prank(lender);
        escrow.approveSale(NFT_ID);

        vm.deal(lender, 5 ether);
        vm.prank(lender);
        (bool success,) = address(escrow).call{value: 5 ether}("");
        require(success, "Lender funding failed");

        vm.prank(seller);
        escrow.finalizeSale(NFT_ID);

        assertEq(realEstate.ownerOf(NFT_ID), buyer);
        assertEq(escrow.getBalance(), 0);
        assertFalse(escrow.isListed(NFT_ID));
    }
}
