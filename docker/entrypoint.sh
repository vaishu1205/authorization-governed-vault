#!/bin/sh

npx hardhat node &
sleep 5
npx hardhat run scripts/deploy.cjs --network localhost

tail -f /dev/null
