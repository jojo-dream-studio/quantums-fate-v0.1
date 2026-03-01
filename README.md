<div align="center">
  <img src="https://img.shields.io/badge/Avalanche-E84142?style=for-the-badge&logo=Avalanche&logoColor=white" alt="Avalanche" />
  <img src="https://img.shields.io/badge/Unity-100000?style=for-the-badge&logo=unity&logoColor=white" alt="Unity" />
  <img src="https://img.shields.io/badge/Solidity-363636?style=for-the-badge&logo=solidity&logoColor=white" alt="Solidity" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Web3-Ready-000000?style=for-the-badge" alt="Web3 Ready" />

  <h1>🪐 Quantums Fate</h1>
  <h3>Architecture & Strategic Overview</h3>
</div>

<br/>

> **The Vision:** A fully on-chain tactical Mecha RPG that utilizes a custom Dual-Tier security architecture to deliver frictionless Web2 gameplay alongside true Web3 cryptographic asset ownership, built natively on the **Avalanche C-Chain**.

## 1. 🎯 Design Philosophy & Goals

- **Zero-Friction Immersion**: Eradicate the onboarding divide between Web2 and Web3 players. You shouldn't need a degree in cryptography to play a great game.
- **Respecting Player Time**: Designed deliberately as a "secondary game." The core loop is built for 2-to-5 minute daily micro-sessions, but scales seamlessly up to 60 minutes for players optimizing complex battle formations and story progression.
- **Pure Engagement**: Gameplay must be inherently addictive and fun, independent of underlying financial mechanics.

### Core Technology Stack
| Layer | Technology |
| :--- | :--- |
| **Smart Contracts** | EIP-2535 Diamond Standard (Infinite Upgradability) |
| **Network** | Avalanche C-Chain |
| **Client Engine** | Unity |
| **Backend Services** | Firebase |

---

## 2. 📉 Market Thesis & Problem Framing
*Strategic development requires grounding every architectural decision in a validated market problem.*

**The Industry Problem (What)**
Traditional game distributors and platforms act as rent-seekers, extracting `60-70%` of a studio's revenue in platform taxes. This leaves studios with single-digit profit margins, suffocating reinvestment into the game itself. 

Web3 solves this by removing the middleman, routing value directly back to the studio and the community. However, current Web3 UX shatters cognitive immersion. Forcing players to sign transactions and pay gas for basic game moves introduces massive friction that destroys retention. 
> **Quantums Fate solves both:** Reclaiming studio margins while delivering a completely frictionless, addictive gameplay loop.

**Target Audience (Who)**
Traditional strategy gamers (ages 16–45) who demand deep tactical gameplay and value real-economy assets, but inherently reject crypto-native friction.

**The Context & The Stakes (Where & Why)**
Abstracting blockchain complexity is not a feature; **it is the only viable path to onboarding the next million gamers.** If we do not solve this friction at the onboarding flow and high-frequency tactical combat loop, the product fails to achieve mainstream market fit.

---

## 3. 🛡️ Unique Value Proposition (UVP)
**The Dual-Tier Security Architecture**

To achieve mainstream adoption, the infrastructure must be invisible. We actively hide all Web3 terminology (Gas, Nonce, RPC) from the user experience, aligning the product entirely with a traditional gamer's mental model.

```mermaid
graph TD
    A[Player] -->|OAuth Google/X| B(Tier 2: Relayer Wallet)
    A -->|Links Personal Wallet| C{Tier 1: Custodial Wallet}
    B -->|Subsidized via Paymaster| D[High-Frequency Gameplay]
    D -->|Instant, Gasless| E[Avalanche C-Chain]
    C -->|Secures Core Assets| E
    B -.->|Revoked Economic Rights| C
```

### 🔹 Tier 2 (The Web2 Baseline)
Onboarding is instantaneous. A player logs in using traditional OAuth (Google/X). Behind the scenes, our server spins up a highly encrypted relayer wallet and **completely subsidizes gas fees via a Paymaster**. To the player, this maps exactly to a standard Web2 game: they click play, and they are immediately in the game.

### 🥇 Tier 1 (The Web3 Upgrade) : Dynamic Permission Downgrading
When a player is ready to participate in the real-value economy, they link their sovereign, personal Web3 custodial wallet. The moment this link occurs, our smart contract architecture dynamically shifts:
- The Tier 2 relayer wallet is instantly stripped of all economic rights.
- It is restricted strictly to high-frequency, non-economic gameplay functions (like moving a unit or battling).
- This completely isolates financial risk, ensuring that even if the Web2 relayer is compromised, the player's core assets are cryptographically secured by Tier 1, all while maintaining a frictionless, sign-free game loop.

---

## 4. ⚙️ Development Scope & The Core Loop
*Strategic discipline requires defining strict boundaries for the MVP. We are isolating the 5-to-30 minute daily objective.*

### ✅ Must-Haves (Implemented in this Repository)
- [x] **Account Abstraction flow**: Web2 account creation securely linkable to a personal crypto wallet.
- [x] **Factory Construction**: Base resource management logic.
- [x] **Deployment Mechanics**: Mecha and Pilot mobilization algorithms.
- [x] **Tactical Grid Combat**: Raiding executed entirely via gasless relayer transactions.
- [x] **Diamond Deployment**: EIP-2535 Diamond Proxy deployment scripts.

### ⏸️ Won't-Haves (Deferred for Post-MVP to maintain focus)
- Complex tokenomic emissions.
- GvG (Guild vs. Guild) infrastructure.
- Advanced PvE campaign content.

---

## 5. 💎 Smart Contract Architecture (EIP-2535)
*To ensure the game can scale, adapt, and iterate, we architected the backend utilizing the EIP-2535 Diamond Standard.*

Live-service gacha games require constant balancing, mechanic patching, and content updates. Immutable, monolithic smart contracts are a death sentence for this genre. The Diamond proxy pattern allows us to route function calls to multiple implementation contracts (**Facets**). This means we can infinitely upgrade game logic **without ever forcing users to migrate their assets or disrupting the live economy**.

### 🧩 Core Facets in this Repository
*(MVP scope subject to post-meeting definition)*

1. **`GasControlFacet`**: Determines network gas sponsorship parameters dynamically based on player tiers (Paid user, F2P, VIP).
2. **`AssetCustodyFacet`**: Handles the Tier 1 **ERC-1155/ERC-721** true ownership, minting logic, core vaulting, and secure transfers.
3. **`TacticalCombatFacet`**: Contains the pure state-transition game logic for Mecha grid movements, formation statistics, and combat resolution.

<br/>
<div align="center">
  <i>Building the future of friction-free, on-chain tactical gaming.</i> 
  <br/>
  <b>Built for AVAX Build Games 🔺</b>
</div>
