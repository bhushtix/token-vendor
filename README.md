# Speedrun Ethereum: Token Vendor

An ERC-20 token and a Vendor contract that sells it for ETH and buys it back. Built for the Speedrun Ethereum token vendor challenge with Solidity, Hardhat and Scaffold-ETH 2, and deployed on Sepolia.

## Live links

- App: <https://challenge-token-vendor-peach-delta.vercel.app>
- Vendor contract (Sepolia, verified): <https://sepolia.etherscan.io/address/0xe62aeff33cf46c5ba5be28e4fee6533cbe8244fe>
- YourToken contract (Sepolia): <https://sepolia.etherscan.io/address/0xaca9aaf51c14639dca4ecde1292debfea34e9d6e>

## How it works

- `YourToken` is an ERC-20 with 18 decimals. Its constructor mints 1000 tokens to the deployer.
- The deploy script sends the whole supply to the Vendor and makes the frontend wallet the Vendor's owner.
- `Vendor` prices tokens at `tokensPerEth = 100`.
- `buyTokens()` is payable. It rejects a zero amount, checks that the Vendor holds enough tokens, transfers them to the buyer and emits `BuyTokens`.
- `sellTokens(amount)` pulls tokens from the seller with `transferFrom`, so the seller must `approve` the Vendor first. It checks that the Vendor holds enough ETH, sends the ETH back and emits `SellTokens`.
- `withdraw()` is `onlyOwner` (OpenZeppelin `Ownable`) and sends the Vendor's ETH to the owner.
- Failures use custom errors such as `InvalidEthAmount`, `InsufficientVendorTokenBalance` and `EthTransferFailed`.

## What I learned

- Why ERC-20 needs `approve` and `transferFrom`: a contract can't take tokens from a wallet without permission, and it can't react when tokens simply arrive.
- Do the checks first and send ETH last.
- Reading the right docs: OpenZeppelin has separate sites for Solidity and other chains.

## Credits

Based on [Scaffold-ETH 2](https://github.com/scaffold-eth/scaffold-eth-2) and the [Speedrun Ethereum](https://speedrunethereum.com) challenges.
