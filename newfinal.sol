// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


error InvalidZeroAddress();
error NotAuthorized();
error NFTDoesNotExist();
error NFTCurrentlyRented();
error ArrayLengthMismatch();
error EmptyArray();
error PriceTooHigh();
error TokenURIEmpty();
error TooManyTokens();
error ReentrancyDetected();

/* --------------------------------------------------------------------------
   ReentrancyGuard (minimal single-file implementation)
   -------------------------------------------------------------------------- */
/**
 * @dev Simple reentrancy guard.
 */
abstract contract ReentrancyGuard {
    uint256 private _status;

    constructor() { _status = 1; }

    modifier nonReentrant() {
        if (_status != 1) revert ReentrancyDetected();
        _status = 2;
        _;
        _status = 1;
    }
}

/* --------------------------------------------------------------------------
   Libraries: Address, Strings, Counters (kept inline for single-file)
   -------------------------------------------------------------------------- */

/**
 * @dev Collection of functions related to the address type.
 * @author OpenZeppelin (inline copy)
 */
library Address {
    /**
     * @notice Returns true if `account` is a contract.
     * @dev This method relies on extcodesize/address.code.length which returns 0 for contracts in construction,
     *      since the code is only stored at the end of the constructor execution.
     * @param account The address to check.
     */
    function isContract(address account) internal view returns (bool) {
        return account.code.length > 0;
    }

    /**
     * @notice Replacement for Solidity's `transfer`: sends `amount` wei to `recipient`.
     * @dev Forward all available gas and revert on errors.
     * @param recipient The payable address receiving ETH.
     * @param amount The amount in wei to send.
     */
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }

    /**
     * @notice Performs a low-level call to `target`.
     */
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @notice Performs a low-level call to `target` with a custom error message.
     */
    function functionCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }

    /**
     * @notice Performs a low-level call to `target` transferring `value` wei.
     */
    function functionCallWithValue(address target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        require(isContract(target), "Address: call to non-contract");

        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @notice Performs a staticcall (read-only).
     */
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }

    /**
     * @notice Performs a staticcall with custom error message.
     */
    function functionStaticCall(address target, bytes memory data, string memory errorMessage) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");
        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @notice Tool to verify call result and revert with provided error message if failed.
     */
    function verifyCallResult(bool success, bytes memory returndata, string memory errorMessage) internal pure returns (bytes memory) {
        if (success) return returndata;
        if (returndata.length > 0) {
            // bubble revert reason
            assembly {
                let returndata_size := mload(returndata)
                revert(add(32, returndata), returndata_size)
            }
        } else {
            revert(errorMessage);
        }
    }
}

/**
 * @title Strings
 * @dev String operations (decimal/hex conversion).
 * @author OpenZeppelin (inline)
 */
library Strings {
    bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";

    /**
     * @notice Converts a `uint256` to its ASCII `string` decimal representation.
     * @param value The uint value to convert.
     */
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }

    /**
     * @notice Converts a `uint256` to its ASCII `string` hexadecimal representation.
     * @param value The uint value.
     */
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0x00";
        uint256 temp = value; uint256 length = 0;
        while (temp != 0) { length++; temp >>= 8; }
        return toHexString(value, length);
    }

    /**
     * @notice Converts `uint256` to hex string with fixed length.
     */
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0"; buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
        require(value == 0, "Strings: hex length insufficient");
        return string(buffer);
    }
}

/**
 * @title Counters
 * @dev Simple counter utility.
 */
library Counters {
    struct Counter { uint256 _value; }
    function current(Counter storage counter) internal view returns (uint256) { return counter._value; }
    function increment(Counter storage counter) internal { unchecked { counter._value += 1; } }
    function decrement(Counter storage counter) internal {
        uint256 value = counter._value;
        require(value > 0, "Counter: decrement overflow");
        unchecked { counter._value = value - 1; }
    }
    function reset(Counter storage counter) internal { counter._value = 0; }
}

/* --------------------------------------------------------------------------
   Interfaces & ERC165 (inline)
   -------------------------------------------------------------------------- */

/**
 * @dev Minimal ERC165 interface implementation.
 */
abstract contract ERC165 {
    /**
     * @notice Query if a contract implements an interface.
     * @param interfaceId The interface identifier, as specified in ERC-165.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}

/**
 * @dev External interface for AccessControl (inline).
 */
interface IAccessControl {
    event RoleAdminChanged(bytes32 indexed role, bytes32 indexed previousAdminRole, bytes32 indexed newAdminRole);
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed sender);
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed sender);
    function hasRole(bytes32 role, address account) external view returns (bool);
    function getRoleAdmin(bytes32 role) external view returns (bytes32);
    function grantRole(bytes32 role, address account) external;
    function revokeRole(bytes32 role, address account) external;
    function renounceRole(bytes32 role, address account) external;
}

/**
 * @dev IERC165 interface (inline).
 */
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

/**
 * @title IERC721Receiver
 * @dev Interface for contracts that want to support safeTransfers from ERC721 asset contracts.
 */
interface IERC721Receiver {
    function onERC721Received(address operator, address from, uint256 tokenId, bytes calldata data) external returns (bytes4);
}

/**
 * @title IERC721
 * @dev Required interface of an ERC721 compliant contract.
 */
interface IERC721 is IERC165 {
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    function balanceOf(address owner) external view returns (uint256 balance);
    function ownerOf(uint256 tokenId) external view returns (address owner);
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external;
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    function transferFrom(address from, address to, uint256 tokenId) external;
    function approve(address to, uint256 tokenId) external;
    function setApprovalForAll(address operator, bool _approved) external;
    function getApproved(uint256 tokenId) external view returns (address operator);
    function isApprovedForAll(address owner, address operator) external view returns (bool);
}

/**
 * @title IERC721Metadata
 * @dev ERC721 metadata extension interface.
 */
interface IERC721Metadata is IERC721 {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function tokenURI(uint256 tokenId) external view returns (string memory);
}

/* --------------------------------------------------------------------------
   AccessControl (inline, documented)
   -------------------------------------------------------------------------- */

/**
 * @title AccessControl
 * @dev Contract module which allows children to implement role-based access control mechanisms.
 * @author OpenZeppelin (inline)
 */
abstract contract AccessControl is ERC165, IAccessControl {
    struct RoleData { mapping(address => bool) members; bytes32 adminRole; }
    mapping(bytes32 => RoleData) private _roles;
    bytes32 public constant DEFAULT_ADMIN_ROLE = 0x00;

    /**
     * @notice Modifier that checks that an account has a specific role.
     * @param role The role to check.
     */
    modifier onlyRole(bytes32 role) {
        _checkRole(role);
        _;
    }

    /**
     * @notice Check if `account` has been granted `role`.
     * @param role The role id.
     * @param account The account to check.
     */
    function hasRole(bytes32 role, address account) public view virtual override returns (bool) {
        return _roles[role].members[account];
    }

    /**
     * @notice Revert with a standard message if `_msgSender()` is missing `role`.
     * @dev Builds the message using string.concat to avoid abi.encodePacked.
     */
    function _checkRole(bytes32 role) internal view virtual {
        _checkRole(role, msg.sender);
    }

    /**
     * @notice Revert with a standard message if `account` is missing `role`.
     * @param role Role id.
     * @param account Address checked.
     */
    function _checkRole(bytes32 role, address account) internal view virtual {
        if (!hasRole(role, account)) {
            // Build readable message using string.concat and Strings.toHexString
            string memory part1 = "AccessControl: account ";
            string memory accountHex = Strings.toHexString(uint160(account), 20);
            string memory part2 = " is missing role ";
            string memory roleHex = Strings.toHexString(uint256(role), 32);
            revert(string.concat(part1, accountHex, part2, roleHex));
        }
    }

    /**
     * @notice Returns the admin role that controls `role`.
     * @param role The role id.
     */
    function getRoleAdmin(bytes32 role) public view virtual override returns (bytes32) {
        return _roles[role].adminRole;
    }

    /**
     * @notice Grants `role` to `account`.
     * @param role The role id.
     * @param account The address to grant the role.
     */
    function grantRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _grantRole(role, account);
    }

    /**
     * @notice Revokes `role` from `account`.
     * @param role The role id.
     * @param account The address to revoke the role.
     */
    function revokeRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _revokeRole(role, account);
    }

    /**
     * @notice Renounce a role for yourself.
     * @param role The role id.
     * @param account The address (must be caller).
     */
    function renounceRole(bytes32 role, address account) public virtual override {
        require(account == msg.sender, "AccessControl: can only renounce roles for self");
        _revokeRole(role, account);
    }

    /**
     * @dev Internal grant role.
     */
    function _grantRole(bytes32 role, address account) internal virtual {
        if (!hasRole(role, account)) {
            _roles[role].members[account] = true;
            emit RoleGranted(role, account, msg.sender);
        }
    }

    /**
     * @dev Internal revoke role.
     */
    function _revokeRole(bytes32 role, address account) internal virtual {
        if (hasRole(role, account)) {
            _roles[role].members[account] = false;
            emit RoleRevoked(role, account, msg.sender);
        }
    }

    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IAccessControl).interfaceId || super.supportsInterface(interfaceId);
    }
}

/* --------------------------------------------------------------------------
   ERC721 implementation (documented)
   -------------------------------------------------------------------------- */

/**
 * @title ERC721
 * @dev Implementation of ERC721 Non-Fungible Token Standard (partial, inline).
 * @author OpenZeppelin (inline)
 */
contract ERC721 is ERC165, IERC721, IERC721Metadata {
    using Address for address;
    using Strings for uint256;

    string private _name;
    string private _symbol;

    mapping(uint256 => address) private _owners;
    mapping(address => uint256) private _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    /**
     * @notice Initializes the contract by setting a `name` and a `symbol`.
     * @param name_ The token name.
     * @param symbol_ The token symbol.
     */
    constructor(string memory name_, string memory symbol_) { _name = name_; _symbol = symbol_; }

    /**
     * @notice See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return interfaceId == type(IERC721).interfaceId
            || interfaceId == type(IERC721Metadata).interfaceId
            || super.supportsInterface(interfaceId);
    }

    /**
     * @notice Returns the number of tokens owned by `owner`.
     */
    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: balance query for the zero address");
        return _balances[owner];
    }

    /**
     * @notice Returns the owner of the `tokenId` token.
     */
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }

    /**
     * @notice Returns token collection name.
     */
    function name() public view virtual override returns (string memory) { return _name; }

    /**
     * @notice Returns token collection symbol.
     */
    function symbol() public view virtual override returns (string memory) { return _symbol; }

    /**
     * @notice Returns token URI for given token id.
     * @dev Uses string.concat where necessary to avoid hash collisions from abi.encodePacked.
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");
        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string.concat(baseURI, tokenId.toString()) : "";
    }

    /**
     * @notice Base URI for computing {tokenURI}.
     */
    function _baseURI() internal view virtual returns (string memory) { return ""; }

    /**
     * @notice Approve address `to` to manage tokenId.
     */
    function approve(address to, uint256 tokenId) public virtual override {
        address owner = ERC721.ownerOf(tokenId);
        require(to != owner, "ERC721: approval to current owner");
        require(msg.sender == owner || isApprovedForAll(owner, msg.sender), "ERC721: approve caller is not owner nor approved for all");
        _approve(to, tokenId);
    }

    /**
     * @notice Get approved address for token id.
     */
    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");
        return _tokenApprovals[tokenId];
    }

    /**
     * @notice Set or unset operator approval for caller's tokens.
     */
    function setApprovalForAll(address operator, bool approved) public virtual override {
        _setApprovalForAll(msg.sender, operator, approved);
    }

    /**
     * @notice Check if operator is approved to manage all tokens of owner.
     */
    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    /**
     * @notice Transfers tokenId token from `from` to `to`.
     */
    function transferFrom(address from, address to, uint256 tokenId) public virtual override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: transfer caller is not owner nor approved");
        _transfer(from, to, tokenId);
    }

    /**
     * @notice Safely transfers token (with no data).
     */
    function safeTransferFrom(address from, address to, uint256 tokenId) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }

    /**
     * @notice Safely transfers token (with data).
     */
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes memory _data) public virtual override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: transfer caller is not owner nor approved");
        _safeTransfer(from, to, tokenId, _data);
    }

    /**
     * @notice Internal safeTransfer implementation that calls onERC721Received on contracts.
     */
    function _safeTransfer(address from, address to, uint256 tokenId, bytes memory _data) internal virtual {
        _transfer(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, _data), "ERC721: transfer to non ERC721Receiver implementer");
    }

    /**
     * @notice Returns whether tokenId exists.
     */
    function _exists(uint256 tokenId) internal view virtual returns (bool) { return _owners[tokenId] != address(0); }

    /**
     * @notice Check whether spender is owner or approved.
     */
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");
        address owner = ERC721.ownerOf(tokenId);
        return (spender == owner || isApprovedForAll(owner, spender) || getApproved(tokenId) == spender);
    }

    /**
     * @notice Safe mint without data.
     */
    function _safeMint(address to, uint256 tokenId) internal virtual { _safeMint(to, tokenId, ""); }

    /**
     * @notice Safe mint with data which may call recipient's onERC721Received.
     */
    function _safeMint(address to, uint256 tokenId, bytes memory _data) internal virtual {
        _mint(to, tokenId);
        require(_checkOnERC721Received(address(0), to, tokenId, _data), "ERC721: transfer to non ERC721Receiver implementer");
    }

    /**
     * @notice Mint tokenId to address to.
     */
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");
        _beforeTokenTransfer(address(0), to, tokenId);
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(address(0), to, tokenId);
        _afterTokenTransfer(address(0), to, tokenId);
    }

    /**
     * @notice Burn tokenId.
     */
    function _burn(uint256 tokenId) internal virtual {
        address owner = ERC721.ownerOf(tokenId);
        _beforeTokenTransfer(owner, address(0), tokenId);
        _approve(address(0), tokenId);
        _balances[owner] -= 1;
        delete _owners[tokenId];
        emit Transfer(owner, address(0), tokenId);
        _afterTokenTransfer(owner, address(0), tokenId);
    }

    /**
     * @notice Transfer internals.
     */
    function _transfer(address from, address to, uint256 tokenId) internal virtual {
        require(ERC721.ownerOf(tokenId) == from, "ERC721: transfer from incorrect owner");
        require(to != address(0), "ERC721: transfer to the zero address");
        _beforeTokenTransfer(from, to, tokenId);
        _approve(address(0), tokenId);
        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
        _afterTokenTransfer(from, to, tokenId);
    }

    /**
     * @notice Approve internals.
     */
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ERC721.ownerOf(tokenId), to, tokenId);
    }

    /**
     * @notice Set approval for all internals.
     */
    function _setApprovalForAll(address owner, address operator, bool approved) internal virtual {
        require(owner != operator, "ERC721: approve to caller");
        _operatorApprovals[owner][operator] = approved;
        emit ApprovalForAll(owner, operator, approved);
    }

    /**
     * @notice Internal function to invoke IERC721Receiver.onERC721Received on `to` if it is a contract.
     * @dev Uses try/catch and bubbles revert reasons (standard pattern).
     */
    function _checkOnERC721Received(address from, address to, uint256 tokenId, bytes memory _data) private returns (bool) {
        if (to.isContract()) {
            try IERC721Receiver(to).onERC721Received(msg.sender, from, tokenId, _data) returns (bytes4 retval) {
                return retval == IERC721Receiver.onERC721Received.selector;
            } catch (bytes memory reason) {
                if (reason.length == 0) { revert("ERC721: transfer to non ERC721Receiver implementer"); }
                assembly { revert(add(32, reason), mload(reason)) }
            }
        } else {
            return true;
        }
    }

    /**
     * @dev Hook that is called before any token transfer. Override in child contracts.
     */
    function _beforeTokenTransfer(address from, address to, uint256 tokenId) internal virtual {}

    /**
     * @dev Hook that is called after any transfer of tokens. Override in child contracts.
     */
    function _afterTokenTransfer(address from, address to, uint256 tokenId) internal virtual {}
}

/* --------------------------------------------------------------------------
   ERC721Burnable
   -------------------------------------------------------------------------- */

/**
 * @title ERC721Burnable
 * @dev ERC721 token that can be irreversibly burned.
 */
abstract contract ERC721Burnable is ERC721 {
    /**
     * @notice Burns `tokenId`.
     * @dev Caller must be owner or approved.
     * @param tokenId The token to burn.
     */
    function burn(uint256 tokenId) public virtual {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: caller is not token owner nor approved");
        _burn(tokenId);
    }
}

/* --------------------------------------------------------------------------
   ERC721URIStorage (kept full)
   -------------------------------------------------------------------------- */

/**
 * @title ERC721URIStorage
 * @dev ERC721 token with storage based token URI management.
 */
abstract contract ERC721URIStorage is ERC721 {
    using Strings for uint256;
    mapping(uint256 => string) private _tokenURIs;

    /**
     * @notice Returns token URI for `tokenId`.
     * @param tokenId token id
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721URIStorage: URI query for nonexistent token");
        string memory _tokenURI = _tokenURIs[tokenId];
        string memory base = _baseURI();
        if (bytes(base).length == 0) return _tokenURI;
        if (bytes(_tokenURI).length > 0) {
            return string.concat(base, _tokenURI);
        }
        return super.tokenURI(tokenId);
    }

    /**
     * @notice Sets `_tokenURI` for `tokenId`.
     * @param tokenId token id
     * @param _tokenURI uri string
     */
    function _setTokenURI(uint256 tokenId, string memory _tokenURI) internal virtual {
        require(_exists(tokenId), "ERC721URIStorage: URI set of nonexistent token");
        _tokenURIs[tokenId] = _tokenURI;
    }

    /**
     * @notice Burns token and clears URI storage.
     * @param tokenId token id
     */
    function _burn(uint256 tokenId) internal virtual override {
        super._burn(tokenId);
        if (bytes(_tokenURIs[tokenId]).length != 0) { delete _tokenURIs[tokenId]; }
    }
}

/* --------------------------------------------------------------------------
   SecureFilmrare (final, single-file)
   -------------------------------------------------------------------------- */

/**
 * @title SecureFilmrare
 * @notice A secure implementation of the Filmrare NFT contract with rental features and admin roles.
 * @dev All interfaces are inline in this single file for ease of verification.
 */
contract SecureFilmrare is ERC721, ERC721URIStorage, ERC721Burnable, AccessControl, ReentrancyGuard {
    using Counters for Counters.Counter;
    using Strings for uint256;

    /// @dev Token ID counter
    Counters.Counter private _tokenIdCounter;

    /// @dev Owner role identifier
    bytes32 public constant OWNER_ROLE = keccak256("OWNER_ROLE");

    /// @dev Maximum batch mint count
    uint256 private constant _MAX_BATCH_MINT = 100;

    /// @dev Maximum allowed price guard
    uint256 private constant _MAX_PRICE = 1e30;

    /// @dev Current admin address (note underscore prefix per style)
    address public _admins;

    /// @dev NFT pricing details
    struct NFTDetails {
        uint256 monthlyPrice;
        uint256 yearlyPrice;
        uint256 transferPrice;
    }

    /// @dev Rental information with compressed expiry (uint48)
    struct RentalInfo {
        address renter;
        uint48 expiry;
    }

    /// @dev Mapping tokenId => pricing
    mapping(uint256 => NFTDetails) public nftDetails;

    /// @dev Mapping tokenId => rental info
    mapping(uint256 => RentalInfo) public rentalInfo;

    /* Events */

    /**
     * @dev Emitted when admin changes.
     */
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    /**
     * @dev Emitted when a token is minted.
     */
    event NFTMinted(address indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when a token is rented.
     */
    event NFTRented(uint256 indexed tokenId, address indexed renter, uint256 expiry);

    /**
     * @dev Emitted when prices are updated.
     */
    event PricesUpdated(uint256 indexed tokenId, uint256 monthlyPrice, uint256 yearlyPrice, uint256 transferPrice);

    /**
     * @dev Emitted when tokenURI is updated.
     */
    event TokenURIUpdated(uint256 indexed tokenId, string tokenURI);

    /**
     * @dev Emitted on constructor initialization.
     */
    event ConstructorInitialized(address indexed admin);

    /**
     * @notice Contract constructor
     * @dev Grants DEFAULT_ADMIN_ROLE and OWNER_ROLE to deployer and emits AdminChanged & ConstructorInitialized.
     * @param name_ Collection name
     * @param symbol_ Collection symbol
     */
    constructor(string memory name_, string memory symbol_) ERC721(name_, symbol_) {
        if (msg.sender == address(0)) revert InvalidZeroAddress();
        _admins = msg.sender;
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(OWNER_ROLE, msg.sender);

        emit ConstructorInitialized(msg.sender);
        emit AdminChanged(address(0), msg.sender);
    }

    /**
     * @notice Change admin and transfer roles.
     * @dev Only OWNER_ROLE may call. Emits AdminChanged.
     * @param newAdmin Address of new admin
     */
    function changeAdmin(address newAdmin) external onlyRole(OWNER_ROLE) {
        if (newAdmin == address(0)) revert InvalidZeroAddress();
        address oldAdmin = _admins;

        _grantRole(DEFAULT_ADMIN_ROLE, newAdmin);
        _grantRole(OWNER_ROLE, newAdmin);
        _revokeRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _revokeRole(OWNER_ROLE, msg.sender);

        _admins = newAdmin;

        emit AdminChanged(oldAdmin, newAdmin);
    }

    /**
     * @notice Set rental for a token.
     * @dev Only OWNER_ROLE. Expiry must be greater than current block.timestamp.
     * @param tokenId Token id to rent
     * @param renter Renter address
     * @param expiry Unix timestamp when rental ends (uint48)
     */
    function rentNFT(uint256 tokenId, address renter, uint48 expiry) external onlyRole(OWNER_ROLE) {
        if (!_exists(tokenId)) revert NFTDoesNotExist();
        require(ownerOf(tokenId) == _admins, "NFT not owned by admin");
        if (expiry <= uint48(block.timestamp)) revert("Expiry must be in the future");

        RentalInfo storage rental = rentalInfo[tokenId];
        if (rental.renter != address(0)) {
            if (rental.expiry >= uint48(block.timestamp)) revert NFTCurrentlyRented();
        }

        rental.renter = renter;
        rental.expiry = expiry;

        emit NFTRented(tokenId, renter, expiry);
    }

    /**
     * @notice Batch mint tokens to admin.
     * @dev Only OWNER_ROLE. nonReentrant for defense-in-depth. All inputs validated before state changes.
     * @param tokenURIs Array of token URI strings
     * @param monthlyPrices Array of monthly prices
     * @param yearlyPrices Array of yearly prices
     * @param transferPrices Array of transfer prices
     */
    function batchMint(
        string[] calldata tokenURIs,
        uint256[] calldata monthlyPrices,
        uint256[] calldata yearlyPrices,
        uint256[] calldata transferPrices
    ) external onlyRole(OWNER_ROLE) nonReentrant {
        uint256 len = tokenURIs.length;
        if (len == 0) revert EmptyArray();
        if (len > _MAX_BATCH_MINT) revert TooManyTokens();
        if (len != monthlyPrices.length || len != yearlyPrices.length || len != transferPrices.length) revert ArrayLengthMismatch();

        address adminCache = _admins;
        for (uint256 i = 0; i < len; ) {
            if (bytes(tokenURIs[i]).length == 0) revert TokenURIEmpty();
            if (monthlyPrices[i] == 0 || yearlyPrices[i] == 0 || transferPrices[i] == 0) revert("Prices must be > 0");
            if (monthlyPrices[i] >= _MAX_PRICE || yearlyPrices[i] >= _MAX_PRICE || transferPrices[i] >= _MAX_PRICE) revert PriceTooHigh();

            uint256 tokenId = _tokenIdCounter.current();
            _tokenIdCounter.increment();

            // State writes performed before potential external calls from _safeMint
            _safeMint(adminCache, tokenId);
            _setTokenURI(tokenId, tokenURIs[i]);

            nftDetails[tokenId] = NFTDetails({
                monthlyPrice: monthlyPrices[i],
                yearlyPrice: yearlyPrices[i],
                transferPrice: transferPrices[i]
            });

            emit NFTMinted(adminCache, tokenId);
            emit PricesUpdated(tokenId, monthlyPrices[i], yearlyPrices[i], transferPrices[i]);

            unchecked { ++i; }
        }
    }

    /**
     * @notice Mint a single token to admin.
     * @dev Only OWNER_ROLE. nonReentrant.
     * @param tokenURI_ Token URI string
     * @param monthlyPrice Monthly rental price
     * @param yearlyPrice Yearly rental price
     * @param transferPrice Price to transfer/sell
     */
    function safeMint(string calldata tokenURI_, uint256 monthlyPrice, uint256 yearlyPrice, uint256 transferPrice) external onlyRole(OWNER_ROLE) nonReentrant {
        if (bytes(tokenURI_).length == 0) revert TokenURIEmpty();
        if (monthlyPrice == 0 || yearlyPrice == 0 || transferPrice == 0) revert("Prices must be > 0");
        if (monthlyPrice >= _MAX_PRICE || yearlyPrice >= _MAX_PRICE || transferPrice >= _MAX_PRICE) revert PriceTooHigh();

        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();

        _safeMint(_admins, tokenId);
        _setTokenURI(tokenId, tokenURI_);

        nftDetails[tokenId] = NFTDetails({
            monthlyPrice: monthlyPrice,
            yearlyPrice: yearlyPrice,
            transferPrice: transferPrice
        });

        emit NFTMinted(_admins, tokenId);
        emit PricesUpdated(tokenId, monthlyPrice, yearlyPrice, transferPrice);
    }

    /**
     * @notice Update token URI for an existing token.
     * @dev Admin, owner, or active renter may update.
     * @param tokenId The token id
     * @param tokenURI_ The new token URI string
     */
    function setTokenURI(uint256 tokenId, string memory tokenURI_) external {
        if (!_exists(tokenId)) revert NFTDoesNotExist();

        address tokenOwner = ownerOf(tokenId);
        RentalInfo storage rental = rentalInfo[tokenId];

        bool isAuthorized = (hasRole(OWNER_ROLE, msg.sender)
            || tokenOwner == msg.sender
            || (rental.renter == msg.sender && rental.expiry > uint48(block.timestamp)));

        if (!isAuthorized) revert NotAuthorized();

        _setTokenURI(tokenId, tokenURI_);
        emit TokenURIUpdated(tokenId, tokenURI_);
    }

    /**
     * @notice Update stored prices for an NFT.
     * @dev Only OWNER_ROLE. Validates input bounds.
     * @param tokenId Token id
     * @param monthlyPrice New monthly price
     * @param yearlyPrice New yearly price
     * @param transferPrice New transfer price
     */
    function updatePrices(uint256 tokenId, uint256 monthlyPrice, uint256 yearlyPrice, uint256 transferPrice) public onlyRole(OWNER_ROLE) {
        if (!_exists(tokenId)) revert NFTDoesNotExist();
        require(monthlyPrice > 0 && yearlyPrice > 0 && transferPrice > 0, "Prices must be > 0");
        require(monthlyPrice < _MAX_PRICE && yearlyPrice < _MAX_PRICE && transferPrice < _MAX_PRICE, "Price too high");

        nftDetails[tokenId] = NFTDetails({
            monthlyPrice: monthlyPrice,
            yearlyPrice: yearlyPrice,
            transferPrice: transferPrice
        });

        emit PricesUpdated(tokenId, monthlyPrice, yearlyPrice, transferPrice);
    }

    /**
     * @notice Transfer token from `from` to `to`.
     * @dev Overrides base transferFrom and checks rental status.
     * @param from Address sending token
     * @param to Address receiving token
     * @param tokenId Token id
     */
    function transferFrom(address from, address to, uint256 tokenId) public override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not owner or approved");
        RentalInfo storage rental = rentalInfo[tokenId];
        require(rental.expiry < uint48(block.timestamp), "NFT is currently rented");
        _transfer(from, to, tokenId);
    }

    /**
     * @notice Safe transfer with data override; checks rental status.
     */
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes memory data) public override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not owner or approved");
        RentalInfo storage rental = rentalInfo[tokenId];
        require(rental.expiry < uint48(block.timestamp), "NFT is currently rented");
        _safeTransfer(from, to, tokenId, data);
    }

    /**
     * @notice Safe transfer without data.
     */
    function safeTransferFrom(address from, address to, uint256 tokenId) public override {
        safeTransferFrom(from, to, tokenId, "");
    }

    /**
     * @notice See {ERC165-supportsInterface}.
     * @dev Combines ERC721 and AccessControl `supportsInterface`.
     */
    function supportsInterface(bytes4 interfaceId) public view override(ERC721, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @notice Returns the token URI for a given token ID.
     * @dev Explicitly overrides both ERC721 and ERC721URIStorage to resolve diamond inheritance.
     * @param tokenId The token ID to query
     * @return The token URI string
     */
    function tokenURI(uint256 tokenId) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    /**
     * @dev Internal burn override to clear tokenURI storage.
     */
    function _burn(uint256 tokenId) internal override(ERC721, ERC721URIStorage) {
        super._burn(tokenId);
    }

    /**
     * @dev Hook called before transfers: clears rental info when ownership changes.
     */
    function _beforeTokenTransfer(address from, address to, uint256 tokenId) internal override {
        super._beforeTokenTransfer(from, to, tokenId);
        if (from != to) {
            delete rentalInfo[tokenId];
        }
    }

    /**
     * @dev Base URI override (empty by default).
     */
    function _baseURI() internal view virtual override returns (string memory) {
        return "";
    }
}
