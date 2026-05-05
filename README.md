# FPGA Protocol Parser Projects

This repository contains two FPGA-based protocol parser implementations for network packet processing.

## Projects

### [pparser](./pparser/) - Two-Stage Cascaded Parser
A protocol parser with a strict two-stage subgraph cascade architecture. All packets go through both lookup stages regardless of path length.

**Architecture:**
- Stage0: Identifies top-level protocol class from EtherType
- Stage1: Performs second-level protocol matching (with bypass entries for short paths)
- Final Resolver: Combines both stage results at a unified exit point

**Supported Paths:**
| Path ID | Protocol Path |
|---------|--------------|
| 0 | Eth → IPv4 |
| 1 | Eth → IPv6 |
| 2 | Eth → MPLS → IPv4 |
| 3 | Eth → MPLS → IPv6 |
| 4 | Eth → MPLS → MPLS → IPv4 |
| 5 | Eth → MPLS → MPLS → IPv6 |
| 6 | Eth → MPLS → EoMPLS |
| 7 | Eth → MPLS → MPLS → EoMPLS |

**Timing:**
- Pipeline Depth: 7 cycles
- Initiation Interval: 1 cycle

### [qparser](./qparser/) - Four-Stage Branching Parser
A protocol parser with a four-stage lookup architecture featuring pre-routing and branch handling.

**Architecture:**
- Pre-TCAM: Determines route type (short/long path)
- Short-TCAM: Handles short path protocols
- Long0-TCAM: First-level long path matching
- Long1-TCAM: Second-level long path matching
- Final Resolver: Unified path decision

**Features:**
- Pre-routing mechanism for branch selection
- Support for complex protocol nesting (e.g., double-layer MPLS)
- Independent lookup paths for different route types

## Directory Structure

```
parser_projects/
├── pparser/                 # Two-stage cascaded parser
│   ├── rtl/                 # RTL source files
│   ├── tb/                  # Testbenches
│   ├── scripts/             # Vivado Tcl scripts
│   ├── README.md            # Project documentation
│   └── parser_architecture.md
│
├── qparser/                 # Four-stage branching parser
│   ├── rtl/                 # RTL source files
│   ├── tb/                  # Testbenches
│   ├── scripts/             # Vivado Tcl scripts
│   ├── xdc/                 # Constraints
│   ├── third_party/         # Xilinx CAM IP
│   └── README.md
│
└── .gitignore
```

## Key Modules (Shared Architecture)

Both parsers share similar module naming conventions:

| Module | Function |
|--------|----------|
| `*_hw_static` | Top-level parser module |
| `*_tcam` | TCAM-based lookup |
| `*_cam_*` | CAM core (data/mask/desc) |
| `*_final_resolver` | Path resolution logic |
| `*_phv_builder` | Protocol Header Vector construction |
| `*_header_bram` | Header storage BRAM |
| `*_rule_bram` | Rule/descriptor storage |
| `*_key_extractor` | Key extraction from headers |
| `*_action_table` | Action descriptor table |

## Known Issues

See individual project READMEs for specific issues and limitations.

## License

MIT License
