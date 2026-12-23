# Rome Builder Board

A public onchain board where Rome builders share app ideas, progress updates and feedback. Every post is a real transaction on Rubicon, the Rome infrastructure chain that settles on Solana, so a builder who uses the board creates real Rubicon infra activity with their own wallet.

Live demo: https://lyantran.github.io/rome-builder-board/
Arena app page: https://arena.mainnet.romeprotocol.xyz/apps/rome-builder-board

## Why it exists

Rome Arena asks builders to bring real wallets to their app on Rubicon infra. A board that only stored posts in the browser would not count. This version connects an EVM wallet, switches it to Rubicon, posts the idea to the board contract and reads the community board back from chain state and `IdeaPosted` events.

## Features

- Connect Wallet with Rabby preferred when detected through EIP 6963 or injected providers, with MetaMask and other injected EVM wallets supported.
- Automatic switch to Rubicon, chain ID 7531, adding the network to the wallet when it is missing.
- Wallet address, network and USDC gas balance shown before posting.
- Fee estimation through Rubicon RPC before signing. Gas on Rubicon is real USDC with 18 decimals on the EVM side.
- Manual ABI encoding for `postIdea(string,string)`, selector `0x7e3fced4`. No CDN and no wallet library dependency.
- Transaction status with an explorer link, then the board reloads from chain.
- Board reads `ideaCount()` and `ideas(uint256)` from the contract and maps `IdeaPosted` logs from recent blocks to transaction links. Nothing is stored in localStorage.
- Responsive layout for desktop and mobile, with all user text rendered through `textContent` to avoid HTML injection from onchain strings.

## Contract and network

| Field | Value |
| --- | --- |
| Network | Rome Rubicon, infrastructure chain on Solana mainnet |
| Chain ID | 7531 (`0x1d6b`) |
| RPC | https://rubicon.mainnet.romeprotocol.xyz/ |
| Explorer | https://explorer.rubicon.mainnet.romeprotocol.xyz/ |
| Gas token | USDC, 18 decimals on the EVM side |
| Board contract | `0xf3bd136eb6e15b00aac2d73dad07e8a966ac9997` |
| Write function | `postIdea(string,string)`, selector `0x7e3fced4` |
| Event | `IdeaPosted(uint256 indexed id, address indexed author, string title)`, topic `0xe921d99602041e229af5fc89343e1cceff615c3b4948e2dc40dc9e873bf0cca2` |

The event shape was verified against a real Rubicon transaction and its receipt, and the getter shape `ideas(uint256)` returning author, title, description, upvotes and timestamp was verified with `eth_call` against the live contract.

## Quick start

Open `index.html` in a browser with an EVM wallet, or serve the folder with any static file server:

```bash
python3 -m http.server 8000
```

Then visit http://localhost:8000, connect your wallet, make sure it holds a small amount of USDC gas on Rubicon, estimate the fee and post your idea. You sign the transaction yourself in your wallet.

## Verification performed

- ABI encoding of `postIdea("A,", "")` matches the calldata of the real Rubicon transaction byte for byte.
- Rubicon RPC returns chain ID `0x1d6b`, contract code at the board address, `ideaCount()` and a decodable `ideas(0)`.
- `eth_getLogs` for the `IdeaPosted` topic returns the real post with the expected id, author and title. The RPC caps log queries at 1,000,000 blocks, so the app paginates recent ranges.
- `eth_estimateGas` and `eth_gasPrice` respond on Rubicon RPC, and the displayed fee is gas multiplied by gas price in USDC.

## Notes

- Posting costs real USDC gas. Always review the fee in your wallet before signing.
- The board shows the newest 24 ideas. Older transaction links may fall outside the recent log window, but the ideas themselves are always read from contract state.
