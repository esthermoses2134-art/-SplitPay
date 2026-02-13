# 💰 SplitPay - Auto Payment Distribution Smart Contract

> Automatically split incoming payments to multiple recipients with precision 🎯

## 🌟 What is SplitPay?

SplitPay is a Clarity smart contract that enables automatic payment distribution to multiple recipients based on predefined percentages. Perfect for royalty splits, revenue sharing, team payments, and collaborative projects!

## ✨ Features

- 🔀 **Multi-Recipient Splits** - Distribute payments to up to 10 recipients
- 📊 **Percentage-Based Distribution** - Define exact percentage shares (must total 100%)
- 🎯 **Precision Calculations** - Automatic calculation and distribution of shares
- 🔒 **Creator Control** - Only split creators can activate/deactivate their splits
- 📝 **Named Splits** - Organize splits with custom names
- ⚡ **Instant Execution** - Execute splits on-demand with STX tokens

## 🚀 Getting Started

### Prerequisites

- Clarinet installed
- Basic understanding of Clarity smart contracts
- STX tokens for testing

### Installation

```bash
clarinet new my-splitpay-project
cd my-splitpay-project
# Copy wattshare.clar to contracts/
```

## 📖 Usage Guide

### Creating a Split

Create a new payment split with multiple recipients:

```clarity
(contract-call? .wattshare create-split
  "Team Revenue"
  (list 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
        'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
  (list u60 u40))
```

### Executing a Split

Distribute your balance according to the split percentages:

```clarity
(contract-call? .wattshare execute-split u1)
```

### Managing Splits

Deactivate a split:
```clarity
(contract-call? .wattshare deactivate-split u1)
```

Reactivate a split:
```clarity
(contract-call? .wattshare activate-split u1)
```

### Reading Split Data

Get split information:
```clarity
(contract-call? .wattshare get-split u1)
```

Get recipient percentage:
```clarity
(contract-call? .wattshare get-recipient-percentage u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🎓 What You'll Learn

- ✅ Payment routing logic in Clarity
- ✅ Percentage calculations and division
- ✅ Multi-recipient payment distribution
- ✅ Map data structures for tracking relationships
- ✅ List processing and iteration
- ✅ STX transfer operations
- ✅ Access control patterns

## 🏗️ Contract Architecture

### Data Structures

- **splits** - Main split configurations
- **split-recipients** - Recipient percentage mappings
- **recipient-list** - Ordered list of recipients
- **recipient-count** - Track number of recipients per split

### Key Functions

| Function | Description |
|----------|-------------|
| `create-split` | Create a new payment split configuration |
| `execute-split` | Distribute balance according to split percentages |
| `deactivate-split` | Disable a split (creator only) |
| `activate-split` | Re-enable a split (creator only) |
| `get-split` | Read split configuration |
| `get-recipient-percentage` | Get percentage for a recipient |

## 🔐 Security Features

- Creator-only management controls
- Percentage validation (must total 100%)
- Active/inactive split states
- Duplicate recipient prevention
- Zero-amount protection

## 💡 Use Cases

- 🎵 **Music Royalties** - Split streaming revenue between artists, producers, and labels
- 🎮 **Game Development** - Distribute game sales to team members
- 📚 **Content Creation** - Share ad revenue between collaborators
- 🏢 **Business Partnerships** - Automate profit distribution
- 🎨 **NFT Sales** - Split proceeds between creators and contributors

## 🧪 Testing

```bash
clarinet test
clarinet console
```

### Example Test Scenarios

1. Create a split with valid percentages
2. Attempt invalid percentage totals
3. Execute split with balance
4. Deactivate/activate splits
5. Query split data

## 📄 License

MIT

## 🤝 Contributing

Contributions welcome! Feel free to submit issues and pull requests.

## 🔗 Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Blockchain](https://www.stacks.co/)

---

Built with ❤️ for the Stacks ecosystem
