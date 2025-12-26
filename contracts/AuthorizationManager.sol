// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract AuthorizationManager {
    using ECDSA for bytes32;

    address public signer;

    struct Authorization {
        address vault;
        address recipient;
        uint256 amount;
        uint256 chainId;
        bytes32 nonce;
    }

    mapping(bytes32 => bool) private consumed;

    constructor(address _signer) {
        signer = _signer;
    }

    function authorizationHash(
        Authorization memory auth
    ) public pure returns (bytes32) {
        return keccak256(
            abi.encode(
                auth.vault,
                auth.recipient,
                auth.amount,
                auth.chainId,
                auth.nonce
            )
        );
    }

    function verifyAuthorization(
        Authorization calldata auth,
        bytes calldata signature
    ) external returns (bool) {
        bytes32 hash = authorizationHash(auth);
        bytes32 message = MessageHashUtils.toEthSignedMessageHash(hash);
        address recovered = ECDSA.recover(message, signature);

        if (recovered != signer) {
            revert();
        }

        if (consumed[hash]) {
            revert();
        }

        consumed[hash] = true;
        return true;
    }
}
