// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/ERC721Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/IERC721Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721URIStorageUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721BurnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/CountersUpgradeable.sol";

/**
 * @title Filmrare NFT Contract
 * @author Filmrare Development Team
 * @notice Upgradeable ERC721 NFT contract with rental functionality
 * @dev Implements UUPS upgrade pattern with role-based access control.
 *      Uses OpenZeppelin's upgradeable contracts for proxy compatibility.
 *      Rental system prevents transfers during active rental periods.
 * @custom:security-contact security@filmrare.com
 */
contract Filmrare is
    Initializable,
    UUPSUpgradeable,
    ERC721Upgradeable,
    ERC721URIStorageUpgradeable,
    ERC721BurnableUpgradeable,
    AccessControlUpgradeable
{
    using CountersUpgradeable for CountersUpgradeable.Counter;

    /// @notice Role identifier for NFT owners with minting and management privileges
    bytes32 public constant OWNER_ROLE = keccak256("OWNER_ROLE");
    
    /// @dev Time buffer to mitigate timestamp manipulation attacks by miners (60 seconds)
    uint256 private constant TIME_BUFFER = 60;
    
    /// @dev Maximum number of tokens that can be minted in a single batch operation
    uint256 private constant MAX_BATCH_SIZE = 100;
    
    /// @dev Maximum price value to prevent arithmetic overflow (10^30 wei)
    uint256 private constant MAX_PRICE = 1e30;

    /// @dev Counter for generating sequential token IDs starting from 0
    CountersUpgradeable.Counter private _tokenIdCounter;
    
    /// @notice Address of the current contract administrator with full control privileges
    address public admins;

    /// @notice NFT pricing structure for rental and purchase
    /// @dev All prices are in wei (1 ether = 10^18 wei)
    struct nftDetailStruct {
        uint256 mnPrice; /// Monthly rental price in wei
        uint256 yrPrice; /// Yearly rental price in wei
        uint256 price;   /// Purchase/transfer price in wei
    }

    /// @notice NFT rental information structure
    /// @dev Tracks current renter and rental expiration time
    struct UserInfo {
        address user;    /// Address of the current renter (address(0) if not rented)
        uint256 expires; /// Unix timestamp when rental expires (0 if not rented)
    }

    /// @notice Maps token ID to its pricing information
    mapping(uint256 => nftDetailStruct) public nftDetail;
    
    /// @notice Maps token ID to its current rental information
    mapping(uint256 => UserInfo) public nftRenteeDetail;

    /// @notice Emitted when an NFT rental is created or updated
    /// @param tokenId The ID of the rented NFT
    /// @param user Address of the renter
    /// @param expires Unix timestamp when the rental expires
    event RentUpdate(uint256 indexed tokenId, address indexed user, uint256 expires);
    
    /// @notice Emitted when NFT pricing is updated
    /// @param tokenId The ID of the NFT
    /// @param mnPrice New monthly rental price
    /// @param yrPrice New yearly rental price
    /// @param price New purchase price
    event PriceUpdate(uint256 indexed tokenId, uint256 mnPrice, uint256 yrPrice, uint256 price);
    
    /// @notice Emitted when an NFT's metadata URI is updated
    /// @param tokenId The ID of the NFT
    /// @param newURI The new token URI
    event TokenURIUpdated(uint256 indexed tokenId, string newURI);
    
    /// @notice Emitted when a new NFT is minted
    /// @param to Address receiving the minted NFT
    /// @param tokenId The ID of the newly minted NFT
    /// @param uri The metadata URI of the NFT
    event NFTMinted(address indexed to, uint256 indexed tokenId, string uri);
    
    /// @notice Emitted when the contract admin is changed
    /// @param previousAdmin Address of the previous admin
    /// @param newAdmin Address of the new admin
    event AdminChanged(address indexed previousAdmin, address indexed newAdmin);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    /**
     * @notice Initialize the contract (replaces constructor for upgradeable contracts)
     * @dev Can only be called once. Sets up all parent contracts and grants roles to deployer.
     *      Must be called immediately after proxy deployment.
     * @param nftName Name of the NFT collection (e.g., "Filmrare Collection")
     * @param nftSymbol Symbol of the NFT collection (e.g., "FILM")
     */
    function initializeContract(string memory nftName, string memory nftSymbol)
        external
        initializer
    {
        __ERC721_init(nftName, nftSymbol);
        __AccessControl_init();
        __ERC721URIStorage_init();
        __UUPSUpgradeable_init();
        __ERC721Burnable_init();

        admins = msg.sender;
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(OWNER_ROLE, msg.sender);
    }

    /**
     * @notice Change the contract admin
     * @dev Transfers DEFAULT_ADMIN_ROLE and OWNER_ROLE to new admin.
     *      Only callable by current admin. Old admin loses all privileges.
     * @param _newAdmin Address of the new admin (cannot be zero address or current admin)
     */
    function changeAdmin(address _newAdmin) external onlyRole(DEFAULT_ADMIN_ROLE) {
        require(_newAdmin != address(0), "Filmrare: zero address not allowed");
        require(_newAdmin != admins, "Filmrare: new admin is the same as old admin");
        
        address oldAdmin = admins;
        
        _revokeRole(DEFAULT_ADMIN_ROLE, admins);
        _revokeRole(OWNER_ROLE, admins);
        
        _grantRole(DEFAULT_ADMIN_ROLE, _newAdmin);
        _grantRole(OWNER_ROLE, _newAdmin);
        
        admins = _newAdmin;
        emit AdminChanged(oldAdmin, _newAdmin);
    }

    /**
     * @notice Rent an NFT to a user for a specified period
     * @dev Validates token ownership by admin, checks for existing rentals, and applies time buffer.
     *      Prevents transfers and burns during active rental period.
     * @param tokenId The token ID to rent (must exist and be owned by admin)
     * @param user Address of the renter (cannot be zero address)
     * @param expires Unix timestamp when the rental expires (must be at least TIME_BUFFER seconds in future)
     */
    function rentNFT(
        uint256 tokenId,
        address user,
        uint256 expires
    ) external onlyRole(OWNER_ROLE) {
        require(_ownerOf(tokenId) != address(0), "Filmrare: token does not exist");
        require(user != address(0), "Filmrare: zero address not allowed");
        require(ownerOf(tokenId) == admins, "Filmrare: not owned by admin");
        require(expires > block.timestamp + TIME_BUFFER, "Filmrare: invalid expiration");
        
        UserInfo storage info = nftRenteeDetail[tokenId];
        if (info.user != user) {
            require(
                info.expires + TIME_BUFFER < block.timestamp,
                "Filmrare: NFT currently rented"
            );
        }
        
        info.user = user;
        info.expires = expires;
        emit RentUpdate(tokenId, user, expires);
    }

    /**
     * @notice Mint a single NFT with pricing information
     * @dev Mints NFT to admin address, sets token URI, and stores pricing data.
     *      Token ID is auto-incremented starting from 0.
     * @param uri Token URI pointing to metadata (typically IPFS hash, cannot be empty)
     * @param _mnPrice Monthly rental price in wei (must be > 0 and < MAX_PRICE)
     * @param _yrPrice Yearly rental price in wei (must be > 0 and < MAX_PRICE)
     * @param _price Purchase/transfer price in wei (must be > 0 and < MAX_PRICE)
     */
    function safeMint(
        string memory uri,
        uint256 _mnPrice,
        uint256 _yrPrice,
        uint256 _price
    ) public onlyRole(OWNER_ROLE) {
        require(bytes(uri).length > 0, "Filmrare: URI cannot be empty");
        require(_mnPrice > 0 && _mnPrice < MAX_PRICE, "Filmrare: invalid monthly price");
        require(_yrPrice > 0 && _yrPrice < MAX_PRICE, "Filmrare: invalid yearly price");
        require(_price > 0 && _price < MAX_PRICE, "Filmrare: invalid transfer price");
        
        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();
        _safeMint(admins, tokenId);
        _setTokenURI(tokenId, uri);

        nftDetail[tokenId] = nftDetailStruct({
            mnPrice: _mnPrice,
            yrPrice: _yrPrice,
            price: _price
        });
        
        emit NFTMinted(admins, tokenId, uri);
        emit TokenURIUpdated(tokenId, uri);
    }

    /**
     * @notice Mint multiple NFTs in a single transaction for gas efficiency
     * @dev All arrays must have equal length. Validates each entry before minting.
     *      Maximum batch size is limited to MAX_BATCH_SIZE to prevent gas limit issues.
     * @param _tokenURI Array of token URIs (each must be non-empty)
     * @param _mnPrice Array of monthly rental prices in wei (each must be > 0 and < MAX_PRICE)
     * @param _yrPrice Array of yearly rental prices in wei (each must be > 0 and < MAX_PRICE)
     * @param _price Array of purchase prices in wei (each must be > 0 and < MAX_PRICE)
     */
    function batchMint(
        string[] calldata _tokenURI,
        uint256[] calldata _mnPrice,
        uint256[] calldata _yrPrice,
        uint256[] calldata _price
    ) external onlyRole(OWNER_ROLE) {
        uint256 length = _tokenURI.length;
        require(length > 0, "Filmrare: empty arrays not allowed");
        require(
            length == _price.length &&
            length == _mnPrice.length &&
            length == _yrPrice.length,
            "Filmrare: array length mismatch"
        );
        require(length <= MAX_BATCH_SIZE, "Filmrare: batch size exceeds limit");
        
        for (uint256 i = 0; i < length; i++) {
            require(bytes(_tokenURI[i]).length > 0, "Filmrare: URI cannot be empty");
            require(_mnPrice[i] > 0 && _mnPrice[i] < MAX_PRICE, "Filmrare: invalid monthly price");
            require(_yrPrice[i] > 0 && _yrPrice[i] < MAX_PRICE, "Filmrare: invalid yearly price");
            require(_price[i] > 0 && _price[i] < MAX_PRICE, "Filmrare: invalid transfer price");
        }
        
        for (uint256 i = 0; i < length; i++) {
            safeMint(_tokenURI[i], _mnPrice[i], _yrPrice[i], _price[i]);
        }
    }

    /**
     * @notice Update pricing for an existing NFT
     * @dev Does not affect active rentals. Only modifies pricing for future transactions.
     * @param tokenId The token ID to update (must exist)
     * @param _mnPrice New monthly rental price in wei (must be > 0 and < MAX_PRICE)
     * @param _yrPrice New yearly rental price in wei (must be > 0 and < MAX_PRICE)
     * @param _price New purchase price in wei (must be > 0 and < MAX_PRICE)
     */
    function updatePrices(
        uint256 tokenId,
        uint256 _mnPrice,
        uint256 _yrPrice,
        uint256 _price
    ) public onlyRole(OWNER_ROLE) {
        require(_ownerOf(tokenId) != address(0), "Filmrare: token does not exist");
        require(_mnPrice > 0 && _mnPrice < MAX_PRICE, "Filmrare: invalid monthly price");
        require(_yrPrice > 0 && _yrPrice < MAX_PRICE, "Filmrare: invalid yearly price");
        require(_price > 0 && _price < MAX_PRICE, "Filmrare: invalid transfer price");
        
        nftDetail[tokenId] = nftDetailStruct({
            mnPrice: _mnPrice,
            yrPrice: _yrPrice,
            price: _price
        });
        
        emit PriceUpdate(tokenId, _mnPrice, _yrPrice, _price);
    }

    /**
     * @notice Update the metadata URI for an existing NFT
     * @dev Useful for fixing metadata errors or updating to new IPFS gateways.
     * @param tokenId The token ID to update (must exist)
     * @param _tokenURI New token URI pointing to metadata (cannot be empty)
     */
    function setTokenURI(uint256 tokenId, string memory _tokenURI)
        external
        onlyRole(OWNER_ROLE)
    {
        require(_ownerOf(tokenId) != address(0), "Filmrare: token does not exist");
        require(bytes(_tokenURI).length > 0, "Filmrare: URI cannot be empty");
        _setTokenURI(tokenId, _tokenURI);
        emit TokenURIUpdated(tokenId, _tokenURI);
    }

    /**
     * @notice Burns (destroys) an NFT permanently
     * @dev Validates that NFT is not currently rented (including TIME_BUFFER).
     *      Clears all associated data (pricing, rental info, URI).
     * @param tokenId The token ID to burn (caller must be owner/approved or have OWNER_ROLE)
     */
    function burn(uint256 tokenId) public virtual override(ERC721BurnableUpgradeable) {
        require(
            _isAuthorized(_ownerOf(tokenId), _msgSender(), tokenId) || hasRole(OWNER_ROLE, _msgSender()),
            "Filmrare: caller is not owner nor approved"
        );
        
        UserInfo storage rental = nftRenteeDetail[tokenId];
        require(rental.expires + TIME_BUFFER < block.timestamp, "Filmrare: cannot burn rented NFT");
        
        _burn(tokenId);
    }

    /**
     * @notice Safely transfer NFT with ERC721Receiver check and rental validation
     * @dev Overrides standard ERC721 transfer to prevent transfers during active rentals.
     *      Only OWNER_ROLE can execute transfers.
     * @param from Current owner address
     * @param to Recipient address (cannot be zero address, must implement ERC721Receiver if contract)
     * @param tokenId Token ID to transfer (must not be currently rented)
     * @param data Additional data to pass to receiver contract
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public override(ERC721Upgradeable) onlyRole(OWNER_ROLE) {
        require(to != address(0), "Filmrare: transfer to the zero address");
        require(_isAuthorized(_ownerOf(tokenId), _msgSender(), tokenId), "Filmrare: not owner or approved");
        require(
            nftRenteeDetail[tokenId].expires + TIME_BUFFER < block.timestamp,
            "Filmrare: NFT is currently rented"
        );
        _safeTransfer(from, to, tokenId, data);
    }

    /**
     * @notice Transfer NFT without ERC721Receiver check but with rental validation
     * @dev Overrides standard ERC721 transfer to prevent transfers during active rentals.
     *      Only OWNER_ROLE can execute transfers. Use safeTransferFrom for contract recipients.
     * @param from Current owner address
     * @param to Recipient address (cannot be zero address)
     * @param tokenId Token ID to transfer (must not be currently rented)
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override(ERC721Upgradeable) onlyRole(OWNER_ROLE) {
        require(to != address(0), "Filmrare: transfer to the zero address");
        require(_isAuthorized(_ownerOf(tokenId), _msgSender(), tokenId), "Filmrare: not owner or approved");
        require(
            nftRenteeDetail[tokenId].expires + TIME_BUFFER < block.timestamp,
            "Filmrare: NFT is currently rented"
        );
        _transfer(from, to, tokenId);
    }

    /**
     * @notice Check if an NFT is currently under an active rental
     * @dev Compares rental expiration timestamp with current block timestamp.
     * @param tokenId The token ID to check (must exist)
     * @return bool True if rental is active (expires > block.timestamp), false otherwise
     */
    function isRented(uint256 tokenId) public view returns (bool) {
        require(_ownerOf(tokenId) != address(0), "Filmrare: token does not exist");
        return nftRenteeDetail[tokenId].expires > block.timestamp;
    }

    /**
     * @notice Get current rental information for an NFT
     * @dev Returns address(0) and 0 if NFT has never been rented or rental expired.
     * @param tokenId The token ID to query (must exist)
     * @return user Address of the current/last renter (address(0) if never rented)
     * @return expires Unix timestamp of rental expiration (0 if never rented)
     */
    function getRentalInfo(uint256 tokenId) public view returns (address user, uint256 expires) {
        require(_ownerOf(tokenId) != address(0), "Filmrare: token does not exist");
        UserInfo memory info = nftRenteeDetail[tokenId];
        return (info.user, info.expires);
    }

    /**
     * @notice Get all pricing information for an NFT
     * @dev Returns pricing in wei. Divide by 10^18 to convert to ether.
     * @param tokenId The token ID to query (must exist)
     * @return mnPrice Monthly rental price in wei
     * @return yrPrice Yearly rental price in wei
     * @return price Purchase/transfer price in wei
     */
    function getPricing(uint256 tokenId)
        public
        view
        returns (uint256 mnPrice, uint256 yrPrice, uint256 price)
    {
        require(_ownerOf(tokenId) != address(0), "Filmrare: token does not exist");
        nftDetailStruct memory detail = nftDetail[tokenId];
        return (detail.mnPrice, detail.yrPrice, detail.price);
    }

    /**
     * @dev Hook called on any token transfer, mint, or burn (OpenZeppelin v5.x).
     *      Automatically clears rental information and pricing when ownership changes.
     *      Handles cleanup during burns (when to == address(0)).
     * @param to Address receiving the token (address(0) for burning)
     * @param tokenId Token ID being transferred
     * @param auth Address authorized to perform the transfer
     * @return address The previous owner of the token
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override(ERC721Upgradeable) returns (address) {
        address from = super._update(to, tokenId, auth);
        
        // Clear rental info on any ownership change (except minting)
        if (from != to && from != address(0)) {
            delete nftRenteeDetail[tokenId];
        }
        
        // Clear all data when burning (to == address(0))
        if (to == address(0)) {
            delete nftDetail[tokenId];
            emit TokenURIUpdated(tokenId, "");
        }
        
        return from;
    }

    /**
     * @dev Returns the token URI for a given token ID.
     *      Override required by multiple inheritance (ERC721 + ERC721URIStorage).
     * @param tokenId Token ID to query
     * @return string Token metadata URI
     */
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721Upgradeable, ERC721URIStorageUpgradeable)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    /**
     * @dev Indicates which interfaces this contract supports (ERC165 standard).
     *      Override required by multiple inheritance (ERC721 + AccessControl).
     * @param interfaceId Interface identifier to check (4-byte selector)
     * @return bool True if interface is supported, false otherwise
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721Upgradeable, ERC721URIStorageUpgradeable, AccessControlUpgradeable)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @dev Authorization check for UUPS upgrades.
     *      Only accounts with DEFAULT_ADMIN_ROLE can upgrade the contract implementation.
     * @param newImplementation Address of the new implementation (unused but required by UUPS)
     */
    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyRole(DEFAULT_ADMIN_ROLE)
    {}

    /**
     * @dev Storage gap for future upgrades.
     *      Reserves 50 storage slots to allow adding new state variables in future versions
     *      without shifting storage layout of child contracts.
     *      See: https://docs.openzeppelin.com/contracts/4.x/upgradeable#storage_gaps
     */
    uint256[50] private __gap;
}