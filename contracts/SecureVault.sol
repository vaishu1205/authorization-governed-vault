// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./AuthorizationManager.sol";

contract SecureVault {
    AuthorizationManager public authorizationManager;

    uint256 public vaultBalance;

    event Deposit(address indexed from, uint256 amount);
    event Withdrawal(address indexed to, uint256 amount);

    constructor(address authorizationManagerAddress) {
        authorizationManager = AuthorizationManager(authorizationManagerAddress);
    }

    receive() external payable {
        vaultBalance += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(
        AuthorizationManager.Authorization calldata auth,
        bytes calldata signature
    ) external {
        authorizationManager.verifyAuthorization(auth, signature);

        if (vaultBalance < auth.amount) {
            revert();
        }

        vaultBalance -= auth.amount;

        (bool success, ) = auth.recipient.call{value: auth.amount}("");
        if (!success) {
            revert();
        }

        emit Withdrawal(auth.recipient, auth.amount);
    }
}
