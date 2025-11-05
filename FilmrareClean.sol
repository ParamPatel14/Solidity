// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @dev Collection of functions related to the address type
 */
library Address {
    /**
     * @dev Returns true if `account` is a contract.
     */
    function isContract(address account) internal view returns (bool) {
        return account.code.length > 0;
    }

    /**
     * @dev Replacement for Solidity's `transfer`: sends `amount` wei to
     * `recipient`, forwarding all available gas and reverting on errors.
     */
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain `call` is an unsafe replacement for a function call: use this
     * function instead.
     */
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`], but with
     * `errorMessage` as a fallback revert reason when `target` reverts.
     */
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     */
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        require(isContract(target), "Address: call to non-contract");

        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but performing a static call.
     */
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-string-}[`functionCall`],
     * but performing a static call.
     */
    function functionStaticCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");

        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @dev Tool to verifies that a low level call was successful, and revert if it wasn't, either by bubbling the
     * revert reason using the provided one.
     */
    function verifyCallResult(
        bool success,
        bytes memory returndata,
        string memory errorMessage
    ) internal pure returns (bytes memory) {
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }
}

/**
 * @dev String operations.
 */
library Strings {
    bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";

    /**
     * @dev Converts a `uint256` to its ASCII `string` decimal representation.
     */
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation.
     */
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
        }
        uint256 temp = value;
        uint256 length = 0;
        while (temp != 0) {
            length++;
            temp >>= 8;
        }
        return toHexString(value, length);
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation with fixed length.
     */
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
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
 * @dev Provides counters that can only be incremented, decremented or reset.
 */
library Counters {
    struct Counter {
        uint256 _value; // default: 0
    }

    function current(Counter storage counter) internal view returns (uint256) {
        return counter._value;
    }

    function increment(Counter storage counter) internal {
        unchecked {
            counter._value += 1;
        }
    }

    function decrement(Counter storage counter) internal {
        uint256 value = counter._value;
        require(value > 0, "Counter: decrement overflow");
        unchecked {
            counter._value = value - 1;
        }
    }

    function reset(Counter storage counter) internal {
        counter._value = 0;
    }
}

/**
 * @dev Implementation of the {IERC165} interface.
 */
abstract contract ERC165 {
    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}

/**
 * @dev External interface of AccessControl declared to support ERC165 detection.
 */
interface IAccessControl {
    /**
     * @dev Emitted when `newAdminRole` is set as ``role``'s admin role, replacing `previousAdminRole`
     */
    event RoleAdminChanged(bytes32 indexed role, bytes32 indexed previousAdminRole, bytes32 indexed newAdminRole);

    /**
     * @dev Emitted when `account` is granted `role`.
     */
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed sender);

    /**
     * @dev Emitted when `account` is revoked `role`.
     */
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed sender);

    /**
     * @dev Returns `true` if `account` has been granted `role`.
     */
    function hasRole(bytes32 role, address account) external view returns (bool);

    /**
     * @dev Returns the admin role that controls `role`.
     */
    function getRoleAdmin(bytes32 role) external view returns (bytes32);

    /**
     * @dev Grants `role` to `account`.
     */
    function grantRole(bytes32 role, address account) external;

    /**
     * @dev Revokes `role` from `account`.
     */
    function revokeRole(bytes32 role, address account) external;

    /**
     * @dev Revokes `role` from the calling account.
     */
    function renounceRole(bytes32 role, address account) external;
}

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 */
interface IERC165 {
    /**
     * @dev Returns true if this contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

/**
 * @title ERC721 token receiver interface
 * @dev Interface for any contract that wants to support safeTransfers
 * from ERC721 asset contracts.
 */
interface IERC721Receiver {
    /**
     * @dev Whenever an {IERC721} `tokenId` token is transferred to this contract via {IERC721-safeTransferFrom}
     * by `operator` from `from`, this function is called.
     */
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}

/**
 * @dev Required interface of an ERC721 compliant contract.
 */
interface IERC721 is IERC165 {
    /**
     * @dev Emitted when `tokenId` token is transferred from `from` to `to`.
     */
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when `owner` enables `approved` to manage the `tokenId` token.
     */
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    /**
     * @dev Emitted when `owner` enables or disables (`approved`) `operator` to manage all of its assets.
     */
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    /**
     * @dev Returns the number of tokens in ``owner``'s account.
     */
    function balanceOf(address owner) external view returns (uint256 balance);

    /**
     * @dev Returns the owner of the `tokenId` token.
     */
    function ownerOf(uint256 tokenId) external view returns (address owner);

    /**
     * @dev Safely transfers `tokenId` token from `from` to `to`.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;

    /**
     * @dev Safely transfers `tokenId` token from `from` to `to`, checking first that contract recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;

    /**
     * @dev Transfers `tokenId` token from `from` to `to`.
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;

    /**
     * @dev Gives permission to `to` to transfer `tokenId` token to another account.
     */
    function approve(address to, uint256 tokenId) external;

    /**
     * @dev Approve or remove `operator` as an operator for the caller.
     */
    function setApprovalForAll(address operator, bool _approved) external;

    /**
     * @dev Returns the account approved for `tokenId` token.
     */
    function getApproved(uint256 tokenId) external view returns (address operator);

    /**
     * @dev Returns if the `operator` is allowed to manage all of the assets of `owner`.
     */
    function isApprovedForAll(address owner, address operator) external view returns (bool);
}

/**
 * @title ERC-721 Non-Fungible Token Standard, optional metadata extension
 * @dev See https://eips.ethereum.org/EIPS/eip-721
 */
interface IERC721Metadata is IERC721 {
    /**
     * @dev Returns the token collection name.
     */
    function name() external view returns (string memory);

    /**
     * @dev Returns the token collection symbol.
     */
    function symbol() external view returns (string memory);

    /**
     * @dev Returns the Uniform Resource Identifier (URI) for `tokenId` token.
     */
    function tokenURI(uint256 tokenId) external view returns (string memory);
}

/**
 * @dev Contract module that allows children to implement role-based access
 * control mechanisms.
 */
abstract contract AccessControl is ERC165, IAccessControl {
    struct RoleData {
        mapping(address => bool) members;
        bytes32 adminRole;
    }

    mapping(bytes32 => RoleData) private _roles;

    bytes32 public constant DEFAULT_ADMIN_ROLE = 0x00;

    /**
     * @dev Modifier that checks that an account has a specific role.
     */
    modifier onlyRole(bytes32 role) {
        _checkRole(role);
        _;
    }

    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IAccessControl).interfaceId || super.supportsInterface(interfaceId);
    }

    /**
     * @dev Returns `true` if `account` has been granted `role`.
     */
    function hasRole(bytes32 role, address account) public view virtual override returns (bool) {
        return _roles[role].members[account];
    }

    /**
     * @dev Revert with a standard message if `_msgSender()` is missing `role`.
     */
    function _checkRole(bytes32 role) internal view virtual {
        _checkRole(role, msg.sender);
    }

    /**
     * @dev Revert with a standard message if `account` is missing `role`.
     */
    function _checkRole(bytes32 role, address account) internal view virtual {
        if (!hasRole(role, account)) {
            revert(
                string(
                    abi.encodePacked(
                        "AccessControl: account ",
                        Strings.toHexString(uint160(account), 20),
                        " is missing role ",
                        Strings.toHexString(uint256(role), 32)
                    )
                )
            );
        }
    }

    /**
     * @dev Returns the admin role that controls `role`.
     */
    function getRoleAdmin(bytes32 role) public view virtual override returns (bytes32) {
        return _roles[role].adminRole;
    }

    /**
     * @dev Grants `role` to `account`.
     */
    function grantRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _grantRole(role, account);
    }

    /**
     * @dev Revokes `role` from `account`.
     */
    function revokeRole(bytes32 role, address account) public virtual override onlyRole(getRoleAdmin(role)) {
        _revokeRole(role, account);
    }

    /**
     * @dev Revokes `role` from the calling account.
     */
    function renounceRole(bytes32 role, address account) public virtual override {
        require(account == msg.sender, "AccessControl: can only renounce roles for self");

        _revokeRole(role, account);
    }

    /**
     * @dev Grants `role` to `account`.
     */
    function _grantRole(bytes32 role, address account) internal virtual {
        if (!hasRole(role, account)) {
            _roles[role].members[account] = true;
            emit RoleGranted(role, account, msg.sender);
        }
    }

    /**
     * @dev Revokes `role` from `account`.
     */
    function _revokeRole(bytes32 role, address account) internal virtual {
        if (hasRole(role, account)) {
            _roles[role].members[account] = false;
            emit RoleRevoked(role, account, msg.sender);
        }
    }
}

/**
 * @dev Implementation of https://eips.ethereum.org/EIPS/eip-721[ERC721] Non-Fungible Token Standard.
 */
contract ERC721 is ERC165, IERC721, IERC721Metadata {
    using Address for address;
    using Strings for uint256;

    // Token name
    string private _name;

    // Token symbol
    string private _symbol;

    // Mapping from token ID to owner address
    mapping(uint256 => address) private _owners;

    // Mapping owner address to token count
    mapping(address => uint256) private _balances;

    // Mapping from token ID to approved address
    mapping(uint256 => address) private _tokenApprovals;

    // Mapping from owner to operator approvals
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    /**
     * @dev Initializes the contract by setting a `name` and a `symbol` to the token collection.
     */
    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }

    /**
     * @dev See {IERC721-balanceOf}.
     */
    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: balance query for the zero address");
        return _balances[owner];
    }

    /**
     * @dev See {IERC721-ownerOf}.
     */
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }

    /**
     * @dev See {IERC721Metadata-name}.
     */
    function name() public view virtual override returns (string memory) {
        return _name;
    }

    /**
     * @dev See {IERC721Metadata-symbol}.
     */
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }

    /**
     * @dev See {IERC721Metadata-tokenURI}.
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");

        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string(abi.encodePacked(baseURI, tokenId.toString())) : "";
    }

    /**
     * @dev Base URI for computing {tokenURI}. If set, the resulting URI for each
     * token will be the concatenation of the `baseURI` and the `tokenId`. Empty
     * by default, can be overridden in child contracts.
     */
    function _baseURI() internal view virtual returns (string memory) {
        return "";
    }

    /**
     * @dev See {IERC721-approve}.
     */
    function approve(address to, uint256 tokenId) public virtual override {
        address owner = ERC721.ownerOf(tokenId);
        require(to != owner, "ERC721: approval to current owner");

        require(
            msg.sender == owner || isApprovedForAll(owner, msg.sender),
            "ERC721: approve caller is not owner nor approved for all"
        );

        _approve(to, tokenId);
    }

    /**
     * @dev See {IERC721-getApproved}.
     */
    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");

        return _tokenApprovals[tokenId];
    }

    /**
     * @dev See {IERC721-setApprovalForAll}.
     */
    function setApprovalForAll(address operator, bool approved) public virtual override {
        _setApprovalForAll(msg.sender, operator, approved);
    }

    /**
     * @dev See {IERC721-isApprovedForAll}.
     */
    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    /**
     * @dev See {IERC721-transferFrom}.
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        //solhint-disable-next-line max-line-length
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: transfer caller is not owner nor approved");

        _transfer(from, to, tokenId);
    }

    /**
     * @dev See {IERC721-safeTransferFrom}.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }

    /**
     * @dev See {IERC721-safeTransferFrom}.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) public virtual override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: transfer caller is not owner nor approved");
        _safeTransfer(from, to, tokenId, _data);
    }

    /**
     * @dev Safely transfers `tokenId` token from `from` to `to`, checking first that contract recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     */
    function _safeTransfer(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {
        _transfer(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, _data), "ERC721: transfer to non ERC721Receiver implementer");
    }

    /**
     * @dev Returns whether `tokenId` exists.
     */
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
    }

    /**
     * @dev Returns whether `spender` is allowed to manage `tokenId`.
     */
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");
        address owner = ERC721.ownerOf(tokenId);
        return (spender == owner || isApprovedForAll(owner, spender) || getApproved(tokenId) == spender);
    }

    /**
     * @dev Safely mints `tokenId` and transfers it to `to`.
     */
    function _safeMint(address to, uint256 tokenId) internal virtual {
        _safeMint(to, tokenId, "");
    }

    /**
     * @dev Same as {xref-ERC721-_safeMint-address-uint256-}[`_safeMint`], with an additional `data` parameter which is
     * forwarded in {IERC721Receiver-onERC721Received} to contract recipients.
     */
    function _safeMint(
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {
        _mint(to, tokenId);
        require(
            _checkOnERC721Received(address(0), to, tokenId, _data),
            "ERC721: transfer to non ERC721Receiver implementer"
        );
    }

    /**
     * @dev Mints `tokenId` and transfers it to `to`.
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
     * @dev Destroys `tokenId`.
     * The approval is cleared when the token is burned.
     */
    function _burn(uint256 tokenId) internal virtual {
        address owner = ERC721.ownerOf(tokenId);

        _beforeTokenTransfer(owner, address(0), tokenId);

        // Clear approvals
        _approve(address(0), tokenId);

        _balances[owner] -= 1;
        delete _owners[tokenId];

        emit Transfer(owner, address(0), tokenId);

        _afterTokenTransfer(owner, address(0), tokenId);
    }

    /**
     * @dev Transfers `tokenId` from `from` to `to`.
     *  As opposed to {transferFrom}, this imposes no restrictions on msg.sender.
     */
    function _transfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {
        require(ERC721.ownerOf(tokenId) == from, "ERC721: transfer from incorrect owner");
        require(to != address(0), "ERC721: transfer to the zero address");

        _beforeTokenTransfer(from, to, tokenId);

        // Clear approvals from the previous owner
        _approve(address(0), tokenId);

        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(from, to, tokenId);

        _afterTokenTransfer(from, to, tokenId);
    }

    /**
     * @dev Approve `to` to operate on `tokenId`
     */
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ERC721.ownerOf(tokenId), to, tokenId);
    }

    /**
     * @dev Approve `operator` to operate on all of `owner` tokens
     */
    function _setApprovalForAll(
        address owner,
        address operator,
        bool approved
    ) internal virtual {
        require(owner != operator, "ERC721: approve to caller");
        _operatorApprovals[owner][operator] = approved;
        emit ApprovalForAll(owner, operator, approved);
    }

    /**
     * @dev Internal function to invoke {IERC721Receiver-onERC721Received} on a target address.
     * The call is not executed if the target address is not a contract.
     */
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) private returns (bool) {
        if (to.isContract()) {
            try IERC721Receiver(to).onERC721Received(msg.sender, from, tokenId, _data) returns (bytes4 retval) {
                return retval == IERC721Receiver.onERC721Received.selector;
            } catch (bytes memory reason) {
                if (reason.length == 0) {
                    revert("ERC721: transfer to non ERC721Receiver implementer");
                } else {
                    assembly {
                        revert(add(32, reason), mload(reason))
                    }
                }
            }
        } else {
            return true;
        }
    }

    /**
     * @dev Hook that is called before any token transfer.
     */
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {}

    /**
     * @dev Hook that is called after any transfer of tokens.
     */
    function _afterTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {}
}

/**
 * @title ERC721 Burnable Token
 * @dev ERC721 Token that can be burned (destroyed).
 */
abstract contract ERC721Burnable is ERC721 {
    /**
     * @dev Burns `tokenId`. See {ERC721-_burn}.
     *
     * Requirements:
     *
     * - The caller must own `tokenId` or be an approved operator.
     */
    function burn(uint256 tokenId) public virtual {
        //solhint-disable-next-line max-line-length
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: caller is not token owner nor approved");
        _burn(tokenId);
    }
}

/**
 * @dev ERC721 token with storage based token URI management.
 */
abstract contract ERC721URIStorage is ERC721 {
    using Strings for uint256;

    // Optional mapping for token URIs
    mapping(uint256 => string) private _tokenURIs;

    /**
     * @dev See {IERC721Metadata-tokenURI}.
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721URIStorage: URI query for nonexistent token");

        string memory _tokenURI = _tokenURIs[tokenId];
        string memory base = _baseURI();

        // If there is no base URI, return the token URI.
        if (bytes(base).length == 0) {
            return _tokenURI;
        }
        // If both are set, concatenate the baseURI and tokenURI (via abi.encodePacked).
        if (bytes(_tokenURI).length > 0) {
            return string(abi.encodePacked(base, _tokenURI));
        }

        return super.tokenURI(tokenId);
    }

    /**
     * @dev Sets `_tokenURI` as the tokenURI of `tokenId`.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function _setTokenURI(uint256 tokenId, string memory _tokenURI) internal virtual {
        require(_exists(tokenId), "ERC721URIStorage: URI set of nonexistent token");
        _tokenURIs[tokenId] = _tokenURI;
    }

    /**
     * @dev See {ERC721-_burn}. This override additionally checks to see if a
     * token-specific URI was set for the token, and if so, it deletes the token URI from
     * the storage mapping.
     */
    function _burn(uint256 tokenId) internal virtual override {
        super._burn(tokenId);

        if (bytes(_tokenURIs[tokenId]).length != 0) {
            delete _tokenURIs[tokenId];
        }
    }
}

/**
 * @title SecureFilmrare - NFT Contract with Rental Functionality
 * @author Filmrare Development Team
 * @notice ERC721 NFT collection with integrated rental system and role-based access control
 * @dev Implements ERC721, ERC721URIStorage, ERC721Burnable, and AccessControl
 *      Rental system prevents transfers during active rental periods with timestamp manipulation protection
 * @custom:security-contact security@filmrare.com
 * @custom:version 1.0.0
 */
contract SecureFilmrare is ERC721, ERC721URIStorage, ERC721Burnable, AccessControl {
    using Counters for Counters.Counter;
    using Strings for uint256;

    // ========== STATE VARIABLES ==========

    /// @dev Counter for uniquely incrementing token IDs
    Counters.Counter private _tokenIdCounter;

    /// @dev The address of the current admin, which receives minted NFTs
    address public admins;

    // ========== CONSTANTS ==========

    /// @dev Role identifier for the contract administrator with full control privileges
    bytes32 public constant OWNER_ROLE = keccak256("OWNER_ROLE");

    /// @dev Maximum number of tokens mintable in a single batch operation to prevent gas limit issues
    uint256 public constant MAX_BATCH_MINT = 100;
    
    /// @dev Maximum allowed price value to prevent arithmetic overflow (1e30 wei = 1e12 ether)
    uint256 public constant MAX_PRICE = 1e30;
    
    /// @dev Time buffer in seconds to mitigate miner timestamp manipulation attacks
    uint256 public constant TIME_BUFFER = 60;

    // ========== STRUCTS ==========

    /// @dev Struct to store pricing details for an NFT
    struct NFTDetails {
        uint256 monthlyPrice;
        uint256 yearlyPrice;
        uint256 transferPrice;
    }

    /// @dev Struct to store the current rental status of an NFT
    struct RentalInfo {
        address renter;
        uint256 expiry;
    }

    // ========== MAPPINGS ==========

    /// @dev Mapping from token ID to its pricing details
    mapping(uint256 => NFTDetails) public nftDetails;
    /// @dev Mapping from token ID to its current rental information
    mapping(uint256 => RentalInfo) public rentalInfo;

    // ========== EVENTS ==========

    /**
     * @dev Emitted when the admin address and roles are transferred
     * @param oldAdmin The address of the previous admin
     * @param newAdmin The address of the new admin
     */
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    /// @dev Emitted when a new token is minted
    /// @param to The address that received the token (the admin)
    /// @param tokenId The ID of the newly minted token
    event NFTMinted(address indexed to, uint256 indexed tokenId);

    /// @dev Emitted when an NFT is rented out
    /// @param tokenId The ID of the token being rented
    /// @param renter The address of the new renter
    /// @param expiry The timestamp when the rental period ends
    event NFTRented(uint256 indexed tokenId, address indexed renter, uint256 expiry);

    /// @dev Emitted when the prices for an NFT are updated
    /// @param tokenId The ID of the token
    /// @param monthlyPrice The new monthly price
    /// @param yearlyPrice The new yearly price
    /// @param transferPrice The new transfer price
    event PricesUpdated(uint256 indexed tokenId, uint256 monthlyPrice, uint256 yearlyPrice, uint256 transferPrice);

    /// @dev Emitted when a token's URI is updated
    /// @param tokenId The ID of the token
    /// @param tokenURI The new token URI string
    event TokenURIUpdated(uint256 indexed tokenId, string tokenURI);

    // ========== CONSTRUCTOR ==========

    /**
     * @notice Initializes the contract with collection name and symbol
     * @dev Constructor sets up ERC721 metadata and grants admin roles to deployer
     * @param name_ The name of the NFT collection
     * @param symbol_ The symbol/ticker of the NFT collection
     * @custom:security-contact security@filmrare.com
     */
    constructor(string memory name_, string memory symbol_) ERC721(name_, symbol_) {
        admins = msg.sender;
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(OWNER_ROLE, msg.sender);
    }

    // ========== ADMIN FUNCTIONS ==========

    /**
     * @notice Changes the contract administrator and transfers all control privileges
     * @dev Revokes all roles from current admin and grants them to new admin. Emits AdminChanged event.
     *      Only callable by current admin with OWNER_ROLE.
     * @param newAdmin Address of the new administrator (cannot be zero address)
     * @custom:emits AdminChanged
     */
    function changeAdmin(address newAdmin) external onlyRole(OWNER_ROLE) {
        require(newAdmin != address(0), "SecureFilmrare: zero address not allowed");
        address oldAdmin = admins;

        // Grant roles to new admin
        _grantRole(DEFAULT_ADMIN_ROLE, newAdmin);
        _grantRole(OWNER_ROLE, newAdmin);

        // Revoke roles from old admin (msg.sender)
        _revokeRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _revokeRole(OWNER_ROLE, msg.sender);

        admins = newAdmin;
        emit AdminChanged(oldAdmin, newAdmin);
    }

    // ========== RENTAL FUNCTIONS ==========

    /**
     * @notice Assigns an NFT to a renter for a specified time period
     * @dev Validates NFT exists, is owned by admin, and rental period hasn't started yet.
     *      Includes 60-second time buffer protection against timestamp manipulation.
     *      Only callable by admin with OWNER_ROLE.
     * @param tokenId The ID of the NFT to rent (must exist and be owned by admin)
     * @param renter The address of the renter (cannot be zero address)
     * @param expiry Unix timestamp when the rental period ends (must be > block.timestamp + 60)
     * @custom:emits NFTRented
     * @custom:security Includes TIME_BUFFER protection against miner timestamp manipulation
     */
    function rentNFT(
        uint256 tokenId,
        address renter,
        uint256 expiry
    ) external onlyRole(OWNER_ROLE) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        require(ownerOf(tokenId) == admins, "SecureFilmrare: token not owned by admin");
        require(renter != address(0), "SecureFilmrare: zero address not allowed");

        require(expiry > block.timestamp + TIME_BUFFER, "SecureFilmrare: expiry too soon");

        // If there's an existing renter, check that the current rental period has expired
        RentalInfo storage rental = rentalInfo[tokenId];
        if (rental.renter != address(0)) {
            require(rental.expiry + TIME_BUFFER < block.timestamp, "SecureFilmrare: token already rented");
        }

        // Update rental information
        rental.renter = renter;
        rental.expiry = expiry;

        emit NFTRented(tokenId, renter, expiry);
    }

    /**
     * @notice Permanently destroys an NFT and removes it from circulation
     * @dev Validates rental period has expired (including 60-second buffer) before burning.
     *      Cleans up all associated data (rental info, pricing details, token URI).
     *      Only callable by admin with OWNER_ROLE.
     * @param tokenId The ID of the token to burn (must not be actively rented)
     * @custom:security Includes TIME_BUFFER to prevent burning during active rental
     */
    function burn(uint256 tokenId) public override onlyRole(OWNER_ROLE) {
        RentalInfo storage rental = rentalInfo[tokenId];
        require(rental.expiry + TIME_BUFFER < block.timestamp, "SecureFilmrare: token currently rented");

        super.burn(tokenId);

        delete rentalInfo[tokenId];
        delete nftDetails[tokenId];
    }

    /**
     * @notice Returns the metadata URI for a specific NFT
     * @dev Overrides both ERC721 and ERC721URIStorage to resolve diamond inheritance.
     *      Returns the custom URI set via _setTokenURI() if available, otherwise falls back to baseURI.
     * @param tokenId The ID of the token to query (must exist)
     * @return The complete URI string pointing to the token's metadata (typically IPFS)
     */
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return ERC721URIStorage.tokenURI(tokenId);
    }

    /**
     * @notice Updates the metadata URI for a specific NFT
     * @dev Authorization: Admin (OWNER_ROLE), token owner, or active renter can update URI.
     *      Validates NFT exists and caller has proper permissions before updating.
     * @param tokenId The token ID to update (must exist)
     * @param tokenURI_ The new URI string pointing to updated metadata (typically IPFS hash)
     * @custom:emits TokenURIUpdated
     */
    function setTokenURI(uint256 tokenId, string memory tokenURI_)
        external
    {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");

        // Check permissions - either owner or current renter with valid rental period
        address tokenOwner = ownerOf(tokenId);
        RentalInfo storage rental = rentalInfo[tokenId];

        bool isAuthorized = (
            hasRole(OWNER_ROLE, msg.sender) ||
            (tokenOwner == msg.sender) ||
            (rental.renter == msg.sender && rental.expiry > block.timestamp)
        );

        require(isAuthorized, "SecureFilmrare: caller not authorized");

        _setTokenURI(tokenId, tokenURI_);
        emit TokenURIUpdated(tokenId, tokenURI_);
    }

    // ========== MINTING FUNCTIONS ==========

    /**
     * @notice Batch mints multiple NFTs in a single transaction for gas efficiency
     * @dev Validates all arrays have matching lengths (max 100 items) and all prices are valid.
     *      Only callable by admin with OWNER_ROLE.
     * @param tokenURIs Array of metadata URI strings (each must be non-empty)
     * @param monthlyPrices Array of monthly rental prices in wei (each 0 < price < 1e30)
     * @param yearlyPrices Array of yearly rental prices in wei (each 0 < price < 1e30)
     * @param transferPrices Array of transfer/purchase prices in wei (each 0 < price < 1e30)
     * @custom:emits NFTMinted (for each minted token)
     * @custom:emits PricesUpdated (for each minted token)
     * @custom:gas-optimization Validates all inputs before minting
     */
    function batchMint(
        string[] calldata tokenURIs,
        uint256[] calldata monthlyPrices,
        uint256[] calldata yearlyPrices,
        uint256[] calldata transferPrices
    ) external onlyRole(OWNER_ROLE) {
        uint256 length = tokenURIs.length;
        require(length > 0, "SecureFilmrare: empty array");
        require(length <= MAX_BATCH_MINT, "SecureFilmrare: batch size exceeds limit");
        require(
            length == monthlyPrices.length &&
            length == yearlyPrices.length &&
            length == transferPrices.length,
            "SecureFilmrare: array length mismatch"
        );

        for (uint256 i; i < length; ) {
            require(bytes(tokenURIs[i]).length > 0, "SecureFilmrare: empty URI");
            require(monthlyPrices[i] > 0 && monthlyPrices[i] < MAX_PRICE, "SecureFilmrare: invalid monthly price");
            require(yearlyPrices[i] > 0 && yearlyPrices[i] < MAX_PRICE, "SecureFilmrare: invalid yearly price");
            require(transferPrices[i] > 0 && transferPrices[i] < MAX_PRICE, "SecureFilmrare: invalid transfer price");
            
            _safeMintSingle(tokenURIs[i], monthlyPrices[i], yearlyPrices[i], transferPrices[i]);
            
            unchecked { ++i; }
        }
    }

    /**
     * @dev Internal helper to mint a single NFT with pricing details
     * @dev Increments token counter, mints to admin, sets URI, and stores pricing.
     *      Uses struct assignment for gas-efficient storage writes.
     * @param tokenURI_ The metadata URI string for the token
     * @param monthlyPrice The monthly rental price in wei
     * @param yearlyPrice The yearly rental price in wei
     * @param transferPrice The transfer/purchase price in wei
     * @return The ID of the newly minted token
     * @custom:emits NFTMinted
     * @custom:emits PricesUpdated
     */
    function _safeMintSingle(
        string memory tokenURI_,
        uint256 monthlyPrice,
        uint256 yearlyPrice,
        uint256 transferPrice
    ) internal returns (uint256) {
        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();
        _safeMint(admins, tokenId);
        _setTokenURI(tokenId, tokenURI_);

        // Gas optimization: Set all values in a single struct assignment
        nftDetails[tokenId] = NFTDetails({
            monthlyPrice: monthlyPrice,
            yearlyPrice: yearlyPrice,
            transferPrice: transferPrice
        });

        emit NFTMinted(admins, tokenId);
        emit PricesUpdated(tokenId, monthlyPrice, yearlyPrice, transferPrice);

        return tokenId;
    }

    /**
     * @notice Mints a single NFT with metadata and pricing information
     * @dev Public wrapper for internal _safeMintSingle function. Validates all inputs.
     *      Only callable by admin with OWNER_ROLE.
     * @param tokenURI_ The metadata URI string (cannot be empty)
     * @param monthlyPrice Monthly rental price in wei (0 < price < 1e30)
     * @param yearlyPrice Yearly rental price in wei (0 < price < 1e30)
     * @param transferPrice Transfer/purchase price in wei (0 < price < 1e30)
     * @custom:emits NFTMinted
     * @custom:emits PricesUpdated
     */
    function safeMint(
        string memory tokenURI_,
        uint256 monthlyPrice,
        uint256 yearlyPrice,
        uint256 transferPrice
    ) public onlyRole(OWNER_ROLE) {
        require(bytes(tokenURI_).length > 0, "SecureFilmrare: empty URI");
        require(monthlyPrice > 0 && monthlyPrice < MAX_PRICE, "SecureFilmrare: invalid monthly price");
        require(yearlyPrice > 0 && yearlyPrice < MAX_PRICE, "SecureFilmrare: invalid yearly price");
        require(transferPrice > 0 && transferPrice < MAX_PRICE, "SecureFilmrare: invalid transfer price");
        
        _safeMintSingle(tokenURI_, monthlyPrice, yearlyPrice, transferPrice);
    }

    // ========== PRICING FUNCTIONS ==========

    /**
     * @notice Updates the pricing information for an existing NFT
     * @dev Validates token exists and all prices are within valid range (0 < price < 1e30).
     *      Does not affect active rentals. Only callable by admin with OWNER_ROLE.
     * @param tokenId The token ID to update (must exist)
     * @param monthlyPrice New monthly rental price in wei (0 < price < 1e30)
     * @param yearlyPrice New yearly rental price in wei (0 < price < 1e30)
     * @param transferPrice New transfer/purchase price in wei (0 < price < 1e30)
     * @custom:emits PricesUpdated
     */
    function updatePrices(
        uint256 tokenId,
        uint256 monthlyPrice,
        uint256 yearlyPrice,
        uint256 transferPrice
    ) public onlyRole(OWNER_ROLE) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        require(monthlyPrice > 0, "SecureFilmrare: invalid monthly price");
        require(yearlyPrice > 0, "SecureFilmrare: invalid yearly price");
        require(transferPrice > 0, "SecureFilmrare: invalid transfer price");
        require(monthlyPrice < MAX_PRICE, "SecureFilmrare: monthly price too high");
        require(yearlyPrice < MAX_PRICE, "SecureFilmrare: yearly price too high");
        require(transferPrice < MAX_PRICE, "SecureFilmrare: transfer price too high");

        // Gas optimization: Set all values in a single struct assignment
        nftDetails[tokenId] = NFTDetails({
            monthlyPrice: monthlyPrice,
            yearlyPrice: yearlyPrice,
            transferPrice: transferPrice
        });

        emit PricesUpdated(tokenId, monthlyPrice, yearlyPrice, transferPrice);
    }

    // ========== TRANSFER FUNCTIONS ==========

    /**
     * @notice Transfers NFT ownership from one address to another
     * @dev Extends ERC721 transferFrom with rental validation (60-second buffer).
     *      Prevents transfers during active rental periods. Clears rental data on transfer.
     *      Requires caller to be owner, approved, or operator.
     * @param from The address of the current owner (must own the token)
     * @param to The address of the new owner (cannot be zero address)
     * @param tokenId The ID of the token to transfer (must not be actively rented)
     * @custom:security Includes TIME_BUFFER protection
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "SecureFilmrare: caller not owner nor approved");
        require(to != address(0), "SecureFilmrare: transfer to zero address");

        RentalInfo storage rental = rentalInfo[tokenId];
        require(rental.expiry + TIME_BUFFER < block.timestamp, "SecureFilmrare: token currently rented");

        _transfer(from, to, tokenId);
    }

    /**
     * @notice Safely transfers NFT with ERC721Receiver compatibility check
     * @dev Extends ERC721 safeTransferFrom with rental validation (60-second buffer).
     *      Prevents transfers during active rental periods. Verifies recipient can handle ERC721 tokens.
     *      Clears rental data on successful transfer.
     * @param from The address of the current owner (must own the token)
     * @param to The address of the new owner (cannot be zero, must implement ERC721Receiver if contract)
     * @param tokenId The ID of the token to transfer (must not be actively rented)
     * @param data Additional calldata to pass to recipient's onERC721Received function
     * @custom:security Includes TIME_BUFFER protection and receiver validation
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public override {
        require(_isApprovedOrOwner(msg.sender, tokenId), "SecureFilmrare: caller not owner nor approved");
        require(to != address(0), "SecureFilmrare: transfer to zero address");

        RentalInfo storage rental = rentalInfo[tokenId];
        require(rental.expiry + TIME_BUFFER < block.timestamp, "SecureFilmrare: token currently rented");

        _safeTransfer(from, to, tokenId, data);
    }

    /**
     * @notice Safely transfers NFT with ERC721Receiver check (no additional data)
     * @dev Wrapper for safeTransferFrom(from, to, tokenId, "") with empty data parameter.
     *      Includes all rental validations and receiver compatibility checks.
     * @param from The address of the current owner
     * @param to The address of the new owner
     * @param tokenId The ID of the token to transfer
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override {
        safeTransferFrom(from, to, tokenId, "");
    }

    // ========== VIEW FUNCTIONS ==========

    /// @notice Returns rental expiry timestamp for a given token
    /// @param tokenId Token ID to query
    /// @return Expiry timestamp (0 if never rented or rental expired)
    function getRentalExpiry(uint256 tokenId) external view returns (uint256) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        return rentalInfo[tokenId].expiry;
    }

    /// @notice Returns renter address for a given token
    /// @param tokenId Token ID to query
    /// @return Renter address (address(0) if not rented)
    function getRenter(uint256 tokenId) external view returns (address) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        return rentalInfo[tokenId].renter;
    }

    /// @notice Checks if a token is currently rented
    /// @param tokenId Token ID to check
    /// @return True if rental is active, false otherwise
    function isCurrentlyRented(uint256 tokenId) external view returns (bool) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        return rentalInfo[tokenId].expiry > block.timestamp;
    }

    /// @notice Returns the monthly rental price for a token
    /// @param tokenId Token ID to query
    /// @return Monthly price in wei
    function getMonthlyPrice(uint256 tokenId) external view returns (uint256) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        return nftDetails[tokenId].monthlyPrice;
    }

    /// @notice Returns the yearly rental price for a token
    /// @param tokenId Token ID to query
    /// @return Yearly price in wei
    function getYearlyPrice(uint256 tokenId) external view returns (uint256) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        return nftDetails[tokenId].yearlyPrice;
    }

    /// @notice Returns the transfer price for a token
    /// @param tokenId Token ID to query
    /// @return Transfer price in wei
    function getTransferPrice(uint256 tokenId) external view returns (uint256) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        return nftDetails[tokenId].transferPrice;
    }

    /// @notice Returns all pricing information for a token
    /// @param tokenId Token ID to query
    /// @return monthlyPrice Monthly rental price in wei
    /// @return yearlyPrice Yearly rental price in wei
    /// @return transferPrice Transfer/purchase price in wei
    function getAllPrices(uint256 tokenId) external view returns (
        uint256 monthlyPrice,
        uint256 yearlyPrice,
        uint256 transferPrice
    ) {
        require(_exists(tokenId), "SecureFilmrare: token does not exist");
        NFTDetails memory details = nftDetails[tokenId];
        return (details.monthlyPrice, details.yearlyPrice, details.transferPrice);
    }

    /// @notice Returns the total number of tokens minted
    /// @return Total token count
    function totalSupply() external view returns (uint256) {
        return _tokenIdCounter.current();
    }

    // ========== INTERNAL FUNCTIONS ==========

    /**
     * @notice Queries if contract implements a specific interface (ERC-165 standard)
     * @dev Resolves diamond inheritance by combining ERC721 and AccessControl interface support.
     *      Returns true for: IERC721, IERC721Metadata, IAccessControl, IERC165.
     * @param interfaceId The 4-byte interface identifier to check
     * @return True if this contract implements the queried interface, false otherwise
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @dev Internal burn implementation resolving diamond inheritance
     * @dev Calls both ERC721 and ERC721URIStorage burn logic to properly clean up:
     *      - Owner/balance mappings (ERC721)
     *      - Token URI storage (ERC721URIStorage)
     * @param tokenId The ID of the token to destroy
     */
    function _burn(uint256 tokenId) internal override(ERC721, ERC721URIStorage) {
        super._burn(tokenId);
    }

    /// @notice Event emitted when rental information is cleared
    /// @param tokenId The ID of the token whose rental was cleared
    event RentalCleared(uint256 indexed tokenId);

    /**
     * @dev Lifecycle hook invoked before any token transfer, mint, or burn
     * @dev Automatically clears rental information when NFT ownership changes.
     *      Preserves pricing data across transfers. Called by OpenZeppelin's ERC721 internal functions.
     * @param from The sender address (address(0) for mints)
     * @param to The recipient address (address(0) for burns)
     * @param tokenId The ID of the token being transferred
     */
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal override {
        super._beforeTokenTransfer(from, to, tokenId);

        // When transferring to a new owner, reset rental information
        if (from != to) {
            delete rentalInfo[tokenId];
            emit RentalCleared(tokenId);
        }
    }
}
