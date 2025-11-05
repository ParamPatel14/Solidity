// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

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
 * @title Secure Filmrare NFT Contract
 * @dev A secure implementation of the Filmrare NFT contract with improved security measures
 */
contract SecureFilmrare is ERC721, ERC721URIStorage, ERC721Burnable, AccessControl {
    // --- Using Directives ---
    using Counters for Counters.Counter;
    using Strings for uint256;
    
    // --- Custom Errors for Gas Optimization ---
    error InvalidAddress();
    error NFTNotExists();
    error NotAdmin();
    error ExpiryNotInFuture();
    error NFTIsRented();
    error NotAuthorized();
    error EmptyArrays();
    error BatchTooLarge();
    error ArrayLengthMismatch();
    error EmptyTokenURI();
    error PriceMustBePositive();
    error PriceTooHigh();

    /// @dev Counter for uniquely incrementing token IDs
    Counters.Counter private _tokenIdCounter;

    /// @dev Role identifier for the owner/admin
    bytes32 public constant OWNER_ROLE = keccak256("OWNER_ROLE");

    /// @dev Max number of tokens that can be minted in one batch
    uint256 private constant _MAX_BATCH_MINT = 100;
    /// @dev Maximum price allowed for NFT prices to prevent overflow/errors
    uint256 private constant _MAX_PRICE = 1e30;

    /// @dev The address of the current admin, which receives minted NFTs
    address public admins;
    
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

    /// @dev Mapping from token ID to its pricing details
    mapping(uint256 => NFTDetails) public nftDetails;
    /// @dev Mapping from token ID to its current rental information
    mapping(uint256 => RentalInfo) public rentalInfo;

    // --- Events ---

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

    /**
     * @dev Constructor to initialize the contract with name and symbol
     * @param name_ The name of the NFT collection
     * @param symbol_ The symbol of the NFT collection
     */
    constructor(string memory name_, string memory symbol_) ERC721(name_, symbol_) {
        admins = msg.sender;
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(OWNER_ROLE, msg.sender);
    }

      /**
        * @notice Function to change admin. This transfers the admin address
     * and all associated control roles (DEFAULT_ADMIN_ROLE, OWNER_ROLE).
        * @dev Can only be called by the current admin (OWNER_ROLE).
        * @param newAdmin Address of new Admin
        */
      function changeAdmin(address newAdmin) external onlyRole(OWNER_ROLE) {
            if (newAdmin == address(0)) revert InvalidAddress();
            address oldAdmin = admins;

        _grantRole(DEFAULT_ADMIN_ROLE, newAdmin);
        _grantRole(OWNER_ROLE, newAdmin);
        
        _revokeRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _revokeRole(OWNER_ROLE, msg.sender);

            admins = newAdmin;
            emit AdminChanged(oldAdmin, newAdmin);
      }

      /**
        * @notice Sets the renter and expiration for an NFT. Can only be called by the admin.
        * @dev The zero address indicates there is no renter.
        * @param tokenId The ID of the NFT to rent
        * @param renter The address of the new renter
        * @param expiry UNIX timestamp when the rental expires
        */
      function rentNFT(
            uint256 tokenId,
            address renter,
            uint256 expiry
      ) external onlyRole(OWNER_ROLE) {
            if (!_exists(tokenId)) revert NFTNotExists();
            if (ownerOf(tokenId) != admins) revert NotAdmin();
            if (expiry <= block.timestamp) revert ExpiryNotInFuture();
            
            RentalInfo storage rental = rentalInfo[tokenId];
            if (rental.renter != address(0)) {
                  if (rental.expiry >= block.timestamp) revert NFTIsRented();
            }

            rental.renter = renter;
            rental.expiry = expiry;
            
            emit NFTRented(tokenId, renter, expiry);
      }

      /**
        * @notice Burns (destroys) a token.
        * @dev Can only be called by the admin. Checks that the token is not actively rented.
        * @param tokenId The ID of the token to burn
        */
      function burn(uint256 tokenId) public override onlyRole(OWNER_ROLE) {
            RentalInfo storage rental = rentalInfo[tokenId];
            if (rental.expiry >= block.timestamp) revert NFTIsRented();
            
            super.burn(tokenId);
            
            delete rentalInfo[tokenId];
            delete nftDetails[tokenId];
      }

      /**
        * @notice Returns the Uniform Resource Identifier (URI) for a token.
        * @dev Overrides the base ERC721 and ERC721URIStorage implementations to ensure correct URI retrieval.
        * @param tokenId The ID of the token.
        * @return string memory The URI string for the token.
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
        * @notice Sets the token URI for a specific NFT.
        * @dev Can be called by the admin (OWNER_ROLE), the token owner, or the current renter (if rental is active).
        * @param tokenId The token ID to update
        * @param tokenURI_ The new URI string to set
        */
      function setTokenURI(uint256 tokenId, string memory tokenURI_) 
            external 
      {
            if (!_exists(tokenId)) revert NFTNotExists();
            
            address tokenOwner = ownerOf(tokenId);
            RentalInfo storage rental = rentalInfo[tokenId];
            
            bool isAuthorized = (
                  hasRole(OWNER_ROLE, msg.sender) || 
                  (tokenOwner == msg.sender) ||
                  (rental.renter == msg.sender && rental.expiry > block.timestamp)
            );
            
            if (!isAuthorized) revert NotAuthorized();
            
            _setTokenURI(tokenId, tokenURI_);
            emit TokenURIUpdated(tokenId, tokenURI_);
      }

      /**
        * @notice Mints multiple NFTs in a single transaction.
        * @dev Can only be called by the admin. Validates array lengths and price constraints.
        * @param tokenURIs Array of token URI strings.
        * @param monthlyPrices Array of monthly prices.
        * @param yearlyPrices Array of yearly prices.
        * @param transferPrices Array of transfer prices.
        */
      function batchMint(
            string[] memory tokenURIs,
            uint256[] memory monthlyPrices,
            uint256[] memory yearlyPrices,
            uint256[] memory transferPrices
      ) external onlyRole(OWNER_ROLE) {
            uint256 len = tokenURIs.length; // Array length caching
            if (len == 0) revert EmptyArrays();
            if (len > _MAX_BATCH_MINT) revert BatchTooLarge();
            if (
                  len != monthlyPrices.length || 
                  len != yearlyPrices.length || 
                  len != transferPrices.length 
            ) revert ArrayLengthMismatch();
            
            // Combined validation and minting in one loop
            for (uint256 i = 0; i < len; i++) {
            if (bytes(tokenURIs[i]).length == 0) revert EmptyTokenURI();
            
            uint256 mPrice = monthlyPrices[i];
            uint256 yPrice = yearlyPrices[i];
            uint256 tPrice = transferPrices[i];

            if (mPrice == 0 || yPrice == 0 || tPrice == 0) revert PriceMustBePositive();
            
            if (mPrice >= _MAX_PRICE || yPrice >= _MAX_PRICE || tPrice >= _MAX_PRICE) {
                revert PriceTooHigh();
            }

                  _safeMintSingle(tokenURIs[i], mPrice, yPrice, tPrice);
            }
      }

      /**
        * @dev Internal helper function to mint a single NFT and set its details.
        * @param tokenURI_ The token URI string.
        * @param monthlyPrice The monthly price.
        * @param yearlyPrice The yearly price.
        * @param transferPrice The transfer price.
        * @return uint256 The ID of the newly minted token.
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
        * @notice Mints a single NFT.
        * @dev Can only be called by the admin. This is a public wrapper for `_safeMintSingle`.
        * @param tokenURI_ The token URI string.
        * @param monthlyPrice The monthly price.
        * @param yearlyPrice The yearly price.
        * @param transferPrice The transfer price.
        */
      function safeMint(
            string memory tokenURI_,
            uint256 monthlyPrice,
            uint256 yearlyPrice,
            uint256 transferPrice
      ) public onlyRole(OWNER_ROLE) {
        if (bytes(tokenURI_).length == 0) revert EmptyTokenURI();
        if (monthlyPrice == 0 || yearlyPrice == 0 || transferPrice == 0) revert PriceMustBePositive();
        if (monthlyPrice >= _MAX_PRICE || yearlyPrice >= _MAX_PRICE || transferPrice >= _MAX_PRICE) {
            revert PriceTooHigh();
        }
            _safeMintSingle(tokenURI_, monthlyPrice, yearlyPrice, transferPrice);
   }

      /**
        * @notice Updates the rental and transfer prices for an NFT.
        * @dev Can only be called by the admin.
        * @param tokenId The token ID to update
        * @param monthlyPrice New monthly rental price
        * @param yearlyPrice New yearly rental price
        * @param transferPrice New transfer price
        */
      function updatePrices(
            uint256 tokenId,
            uint256 monthlyPrice,
            uint256 yearlyPrice,
            uint256 transferPrice
      ) public onlyRole(OWNER_ROLE) {
            if (!_exists(tokenId)) revert NFTNotExists();
            if (monthlyPrice == 0 || yearlyPrice == 0 || transferPrice == 0) revert PriceMustBePositive();
        if (monthlyPrice >= _MAX_PRICE || yearlyPrice >= _MAX_PRICE || transferPrice >= _MAX_PRICE) {
            revert PriceTooHigh();
        }
            
            nftDetails[tokenId] = NFTDetails({
                  monthlyPrice: monthlyPrice,
                  yearlyPrice: yearlyPrice,
                  transferPrice: transferPrice
            });
            
            emit PricesUpdated(tokenId, monthlyPrice, yearlyPrice, transferPrice);
      }

      /**
        * @notice Transfers ownership of an NFT from one address to another.
        * @dev Overrides the base ERC721 `transferFrom`. Requires the caller to be the owner or approved.
        * @dev Adds a check to ensure the token is not actively rented.
        * @param from The address of the current owner.
        * @param to The address of the new owner.
        * @param tokenId The ID of the token to transfer.
        */
      function transferFrom(
            address from,
            address to,
            uint256 tokenId
      ) public override {
            if (!_isApprovedOrOwner(msg.sender, tokenId)) revert NotAuthorized();
            
            RentalInfo storage rental = rentalInfo[tokenId];
            if (rental.expiry >= block.timestamp) revert NFTIsRented();
            
            _transfer(from, to, tokenId);
      }

      /**
        * @notice Safely transfers ownership of an NFT, checking for ERC721Receiver compatibility on contracts.
        * @dev Overrides the base ERC721 `safeTransferFrom`. Requires the caller to be the owner or approved.
        * @dev Adds a check to ensure the token is not actively rented.
        * @param from The address of the current owner.
        * @param to The address of the new owner.
        * @param tokenId The ID of the token to transfer.
        * @param data Additional data to send with the call to the recipient.
        */
      function safeTransferFrom(
            address from,
            address to,
            uint256 tokenId,
            bytes memory data
      ) public override {
            if (!_isApprovedOrOwner(msg.sender, tokenId)) revert NotAuthorized();
            
            RentalInfo storage rental = rentalInfo[tokenId];
            if (rental.expiry >= block.timestamp) revert NFTIsRented();
            
            _safeTransfer(from, to, tokenId, data);
      }

      /**
        * @notice Safely transfers ownership of an NFT (without data).
        * @dev Overrides the base ERC721 `safeTransferFrom`.
        * @param from The address of the current owner.
        * @param to The address of the new owner.
        * @param tokenId The ID of the token to transfer.
        */
      function safeTransferFrom(
            address from,
            address to,
            uint256 tokenId
      ) public override {
            safeTransferFrom(from, to, tokenId, "");
      }

      /**
        * @notice Checks if the contract supports a specific interface.
        * @dev Overrides to combine support for both ERC721 and AccessControl interfaces.
        * @param interfaceId The EIP-165 interface ID.
        * @return bool True if the interface is supported.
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
        * @dev Internal burn function. Overrides base implementations from ERC721 and ERC721URIStorage
        * @dev to ensure `_tokenURIs` mapping is also cleaned up.
        * @param tokenId The ID of the token to burn.
        */
      function _burn(uint256 tokenId) internal override(ERC721, ERC721URIStorage) {
            super._burn(tokenId);
      }

      /**
        * @dev Hook called before any token transfer. Overrides the base ERC721 hook.
        * @dev Used here to automatically clear rental information when a token is transferred to a new owner.
        * @param from The address of the sender.
            * @param to The address of the recipient.
            * @param tokenId The ID of the token.
        */
      function _beforeTokenTransfer(
            address from,
            address to,
            uint256 tokenId
      ) internal override {
            super._beforeTokenTransfer(from, to, tokenId);
            
            // When transferring to a new owner, reset rental information
            if (from != to) {
                  // Reset rental information but preserve NFT pricing details
                  delete rentalInfo[tokenId];
            }
      }
}