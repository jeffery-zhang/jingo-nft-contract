// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract JingoNFT is ERC721URIStorage, Ownable {  
  struct MintRecord {
    address to;
    uint256 tokenId;
    string tokenURI;
    uint256 timestamp;
  }

  struct TransferRecord {
    address from;
    address to;
    uint256 tokenId;
    uint256 timestamp;
  }

  // 记录tokenId
  uint256 private _tokenIds;
  // 记录总转移量
  uint256 private _totalTransfer;
  // 铸造记录, 可按tokenId查询
  mapping(uint256 => MintRecord) private _mintHistory;
  // 转移记录, 可按tokenId查询
  mapping(uint256 => TransferRecord) private _transferHistory;

  // events
  event Minted(address indexed to, uint256 indexed tokenId, string tokenURI);
  event Transferred(address indexed from, address indexed to, uint256 indexed tokenId, uint256 timestamp);
  event Burned(uint256 indexed tokenId);


  constructor(address initialOwner) ERC721("JingoNFT", "Jingo") Ownable(initialOwner) {}
  
  /**
   * @dev 获取合约所有者
   */
  function viewOwner() public view returns (address) {
    return owner();
  }

  /**
   * @dev 获取当前总供应量
   */
  function totalSupply() public view returns (uint256) {
    return _tokenIds;
  }

  /**
   * @dev 获取所有铸造记录
   */
  function viewAllMintedNFTs() public view returns (MintRecord[] memory) {
    uint256 total = totalSupply();
    MintRecord[] memory records = new MintRecord[](total);

    for (uint i = 0; i < total; i++) {
      // tokenId 从1开始
      records[i] = _mintHistory[i + 1];
    }

    return records;
  }

  /**
   * @dev 获取所有转移记录
   */
  function viewAllTransferedNFTs() public view returns (TransferRecord[] memory) {
    uint256 total = _totalTransfer;
    TransferRecord[] memory records = new TransferRecord[](total);

    for (uint i = 0; i < total; i++) {
      // tokenId 从1开始
      records[i] = _transferHistory[i + 1];
    }

    return records;
  }

  /**
   * @dev 铸造 NFT
   * @param tokenURI 元数据 URI（IPFS 链接，如 ipfs://Qm...）
   * @return 新铸造的 tokenId
   */
  function mintNFT(string memory tokenURI) public returns (uint256) {
    require(bytes(tokenURI).length > 0, "JingoNFT: tokenURI is empty");
    _tokenIds++;
    uint256 newTokenId = _tokenIds;

    _safeMint(msg.sender, newTokenId);
    _setTokenURI(newTokenId, tokenURI);

    emit Minted(msg.sender, newTokenId, tokenURI);
    _mintHistory[newTokenId] = MintRecord({to: msg.sender, tokenId: newTokenId, tokenURI: tokenURI, timestamp: block.timestamp});

    return newTokenId;
  }

  /**
   * @dev 转移 NFT
   * @param from 发送者地址
   * @param to 接收者地址
   * @param tokenId 要转移的 tokenId
   */
  function transferNFT(address from, address to, uint256 tokenId) public {
    require(_ownerOf(tokenId) == msg.sender, "JingoNFT: caller is not the owner");
    safeTransferFrom(from, to, tokenId);
    _transferHistory[tokenId] = TransferRecord({from: from, to: to, tokenId: tokenId, timestamp: block.timestamp});
    emit Transferred(from, to, tokenId, block.timestamp);
    _totalTransfer++;
  }

  /**
   * @dev 销毁 NFT
   * @param tokenId 要销毁的 NFT ID
   */
  function burn(uint256 tokenId) public {
    require(_ownerOf(tokenId) == msg.sender, "JingoNFT: caller is not the owner");
    _burn(tokenId);
    delete _mintHistory[tokenId];

    emit Burned(tokenId);
  }
}
