//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract NFTMarketplace is ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Listing {
        address seller;
        uint256 price;
    }

    IERC20 public immutable i_paymentToken;

    mapping(address => mapping(uint256 => Listing)) public s_listings;

    event ItemListed(
        address indexed seller,
        address indexed nftAddress,
        uint256 indexed tokenId,
        uint256 price
    );

    event ItemBought(
        address indexed buyer,
        address indexed nftAddress,
        uint256 indexed tokenId,
        uint256 price
    );

    event ItemCanceled(
        address indexed seller,
        address indexed nftAddress,
        uint256 indexed tokenId
    );

    error NotListed();
    error NotSeller();

    constructor(address paymentToken) {
        require(paymentToken != address(0), "Invalid payment token");

        i_paymentToken = IERC20(paymentToken);
    }

    modifier onlySeller(address nftAddress, uint256 tokenId) {
        address seller = s_listings[nftAddress][tokenId].seller;

        if (seller == address(0)) {
            revert NotListed();
        }

        if (seller != msg.sender) {
            revert NotSeller();
        }
        _;
    }

    function getListing(
        address nftAddress,
        uint256 tokenId
    ) external view returns (Listing memory) {
        return s_listings[nftAddress][tokenId];
    }

    function listItem(
        address nftAddress,
        uint256 tokenId,
        uint256 price
    ) external nonReentrant {
        require(uint256(price) > 0, "Price must be above zero");

        IERC721 nft = IERC721(address(nftAddress));

        require(nft.ownerOf(tokenId) == msg.sender, "Not owner");

        require(
            nft.getApproved(tokenId) == address(this) ||
                nft.isApprovedForAll(msg.sender, address(this)),
            "Marketplace not approved"
        );

        require(
            s_listings[nftAddress][tokenId].seller != msg.sender,
            "Already listed"
        );

        s_listings[nftAddress][tokenId] = Listing({
            seller: msg.sender,
            price: price
        });

        emit ItemListed(msg.sender, nftAddress, tokenId, price);
    }

    function buyItem(
        address nftAddress,
        uint256 tokenId,
        uint256 expectedPrice
    ) external nonReentrant {
        Listing memory listing = s_listings[nftAddress][tokenId];

        require(listing.seller != address(0), "Not listed");
        require(listing.price == expectedPrice, "Price changed");

        IERC721 nft = IERC721(nftAddress);

        require(
            nft.ownerOf(tokenId) == listing.seller,
            "Seller no longer owner"
        );

        delete s_listings[nftAddress][tokenId];

        i_paymentToken.safeTransferFrom(
            msg.sender,
            listing.seller,
            listing.price
        );

        nft.safeTransferFrom(listing.seller, msg.sender, tokenId);

        emit ItemBought(msg.sender, nftAddress, tokenId, listing.price);
    }

    function cancelListing(
        address nftAddress,
        uint256 tokenId
    ) external nonReentrant onlySeller(nftAddress, tokenId) {
        delete s_listings[nftAddress][tokenId];

        emit ItemCanceled(msg.sender, nftAddress, tokenId);
    }

    function updateListing(
        address nftAddress,
        uint256 tokenId,
        uint256 newPrice
    ) external nonReentrant onlySeller(nftAddress, tokenId) {
        require(newPrice > uint256(0), "Price must be above zero");
        require(
            IERC721(nftAddress).ownerOf(tokenId) == msg.sender,
            "Not Owner"
        );

        s_listings[nftAddress][tokenId].price = newPrice;
    }
}
