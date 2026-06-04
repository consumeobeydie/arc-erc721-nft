// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract ArcNFT is ERC721URIStorage, Ownable {
    uint256 public tokenCounter;
    uint256 public maxSupply;
    uint256 public mintPrice;
    bool public isMintingActive;

    event NFTMinted(address indexed to, uint256 indexed tokenId, string tokenURI);
    event MintingStatusChanged(bool isActive);
    event MintPriceUpdated(uint256 newPrice);

    constructor(
        string memory name,
        string memory symbol,
        uint256 _maxSupply,
        uint256 _mintPrice
    ) ERC721(name, symbol) Ownable(msg.sender) {
        tokenCounter = 0;
        maxSupply = _maxSupply;
        mintPrice = _mintPrice;
        isMintingActive = false;
    }

    modifier mintingActive() {
        require(isMintingActive, "Minting is not active");
        _;
    }

    function mint(address to, string memory uri) public payable mintingActive {
        require(tokenCounter < maxSupply, "Max supply reached");
        require(msg.value >= mintPrice, "Insufficient payment");

        uint256 tokenId = tokenCounter;
        tokenCounter++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);

        emit NFTMinted(to, tokenId, uri);
    }

    function ownerMint(address to, string memory uri) public onlyOwner {
        require(tokenCounter < maxSupply, "Max supply reached");

        uint256 tokenId = tokenCounter;
        tokenCounter++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);

        emit NFTMinted(to, tokenId, uri);
    }

    function setMintingActive(bool _isActive) public onlyOwner {
        isMintingActive = _isActive;
        emit MintingStatusChanged(_isActive);
    }

    function setMintPrice(uint256 _mintPrice) public onlyOwner {
        mintPrice = _mintPrice;
        emit MintPriceUpdated(_mintPrice);
    }

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        payable(owner()).transfer(balance);
    }

    function totalSupply() public view returns (uint256) {
        return tokenCounter;
    }

    function remainingSupply() public view returns (uint256) {
        return maxSupply - tokenCounter;
    }
}
