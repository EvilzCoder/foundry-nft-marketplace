//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract OurNFT is ERC721 {
    using SafeERC20 for IERC20;

    IERC20 public immutable i_paymentToken;
    address public immutable i_treasury;

    uint256 public constant MINT_PRICE = 50;
    uint256 public constant MAX_SUPPLY = 1000;

    uint256 private s_tokenCounter;

    constructor(
        address paymentToken,
        address treasury
    ) ERC721("Our NFT", "ONFT") {
        require(paymentToken != address(0), "Invalid token");
        require(treasury != address(0), "Invalid treasury");

        i_paymentToken = IERC20(paymentToken);
        i_treasury = treasury;
    }

    function mint() external {
        require(s_tokenCounter < MAX_SUPPLY, "Sold out");
        uint256 tokenId = s_tokenCounter + 1;
        s_tokenCounter = tokenId;
        i_paymentToken.safeTransferFrom(msg.sender, i_treasury, MINT_PRICE);
        _safeMint(msg.sender, tokenId);
    }

    function _baseURI() internal pure override returns (string memory) {
        return
            "ipfs://bafybeid7g6m26pqjxepgywj2ukaoswm3khr7co6lyjwumhhjz5sqyht3ru/";
    }
}
