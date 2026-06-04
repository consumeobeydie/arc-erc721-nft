// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "forge-std/Test.sol";
import "../src/ArcNFT.sol";

contract ArcNFTTest is Test {
    ArcNFT nft;
    address owner;
    address user1;
    address user2;

    string constant NAME = "Arc NFT Collection";
    string constant SYMBOL = "ARCNFT";
    uint256 constant MAX_SUPPLY = 100;
    uint256 constant MINT_PRICE = 0.01 ether;
    string constant TOKEN_URI = "ipfs://QmTest123/metadata.json";

    function setUp() public {
        owner = address(this);
        user1 = address(0x1234);
        user2 = address(0x5678);
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
        nft = new ArcNFT(NAME, SYMBOL, MAX_SUPPLY, MINT_PRICE);
    }

    function testInitialState() public view {
        assertEq(nft.name(), NAME);
        assertEq(nft.symbol(), SYMBOL);
        assertEq(nft.maxSupply(), MAX_SUPPLY);
        assertEq(nft.mintPrice(), MINT_PRICE);
        assertEq(nft.tokenCounter(), 0);
        assertFalse(nft.isMintingActive());
    }

    function testOwnerMint() public {
        nft.ownerMint(user1, TOKEN_URI);
        assertEq(nft.totalSupply(), 1);
        assertEq(nft.ownerOf(0), user1);
        assertEq(nft.tokenURI(0), TOKEN_URI);
    }

    function testPublicMint() public {
        nft.setMintingActive(true);
        vm.prank(user1);
        nft.mint{value: MINT_PRICE}(user1, TOKEN_URI);
        assertEq(nft.totalSupply(), 1);
        assertEq(nft.ownerOf(0), user1);
    }

    function testCannotMintWhenInactive() public {
        vm.prank(user1);
        vm.expectRevert("Minting is not active");
        nft.mint{value: MINT_PRICE}(user1, TOKEN_URI);
    }

    function testCannotMintInsufficientPayment() public {
        nft.setMintingActive(true);
        vm.prank(user1);
        vm.expectRevert("Insufficient payment");
        nft.mint{value: 0.001 ether}(user1, TOKEN_URI);
    }

    function testSetMintingActive() public {
        nft.setMintingActive(true);
        assertTrue(nft.isMintingActive());
        nft.setMintingActive(false);
        assertFalse(nft.isMintingActive());
    }

    function testSetMintPrice() public {
        nft.setMintPrice(0.05 ether);
        assertEq(nft.mintPrice(), 0.05 ether);
    }

    function testRemainingSupply() public {
        assertEq(nft.remainingSupply(), MAX_SUPPLY);
        nft.ownerMint(user1, TOKEN_URI);
        assertEq(nft.remainingSupply(), MAX_SUPPLY - 1);
    }

    function testWithdraw() public {
        nft.setMintingActive(true);
        vm.prank(user1);
        nft.mint{value: MINT_PRICE}(user1, TOKEN_URI);
        uint256 balanceBefore = address(this).balance;
        nft.withdraw();
        assertEq(address(this).balance, balanceBefore + MINT_PRICE);
    }

    function testNFTMintedEvent() public {
        vm.expectEmit(true, true, true, true);
        emit ArcNFT.NFTMinted(user1, 0, TOKEN_URI);
        nft.ownerMint(user1, TOKEN_URI);
    }

    function testOnlyOwnerCanMintFree() public {
        vm.prank(user1);
        vm.expectRevert();
        nft.ownerMint(user2, TOKEN_URI);
    }

    receive() external payable {}
}
