## IEEE 1685-2022 IP-XACT Specification Outline

**IP-XACT** (IEEE 1685-2022) is an XML-based standard for packaging, integrating, and reusing intellectual property blocks across automated electronic design tool flows.[1][2][3]

### **Core Purpose**

Single-source electronic data book enabling consistent IP description, automated tool flows, and seamless IP exchange between design environments—from specification through implementation.[4][5][6]

### **1. Motivation & Scope**

**Problem Domain:** Inconsistent IP hand-off, manual integration errors, incompatible vendor descriptions, and error-prone system assembly[7][8][9]

**Solution:** Standard XML schema for IP metadata describing components, interconnections, memory maps, bus interfaces, and automated generator flows[3][10][11]

**Adoption Path:** SPIRIT Consortium (2003-2009) → IEEE 1685-2009 → IEEE 1685-2014 → **IEEE 1685-2022** (latest)[2][9]

### **2. Document Types**

IP-XACT defines 9 top-level XML document types:[9][11]

#### **Component** - IP metadata container[4][9]

- Ports (wire, transactional, structured)
- Bus interfaces with protocol bindings
- Memory maps (registers, fields, address blocks)
- Address spaces with bus interface bridges
- Views (RTL, TLM, synthesis, verification)
- File sets with implementation paths
- Parameters (module/model configuration)
- Power domains

#### **Design** - Hierarchical system structure[9][4]

- Component instances with parameter values
- Interconnections (bus interfaces, ad hoc ports)
- Hierarchy references
- Power domain bindings

#### **Design Configuration** - View selection[12][9]

- Active views per component instance
- Abstractor instances for mixed-abstraction connections
- Generator parameter overrides

#### **Bus Definition** - Protocol abstraction-independent properties[4][9]

- Direct/indirect connection support
- Address calculation applicability
- System group definitions

#### **Abstraction Definition** - Protocol representation[9][4]

- Logical port definitions (direction, width, driver type)
- Initiator/target port mappings
- Packet/serial/multiplexed bus support
- Qualifier constraints (clock, reset, interrupt)

#### **Type Definitions** (NEW in 2022)[13][9]

- Memory map definitions (reusable templates)
- Register definitions (parameterized)
- Field definitions
- Address block definitions
- Enumerations and access policies
- External type references with configurableElements

#### **Abstractor** - Communication abstraction converter[14][9]

- TLM-to-RTL/RTL-to-TLM bridge component
- Referenced in design configurations
- Contains exactly two bus interfaces

#### **Generator Chain** - Automated flow sequences[15][12][9]

- Ordered generator execution
- Tool URLs and parameters
- Hierarchical chain composition
- Script-based SoC flow automation

#### **Catalog** - IP library management[4][9]

- VLNV-to-file URL mappings
- Multi-document collection indexing
- Design environment integration

### **3. Fundamental Concepts**

**VLNV Identifier:** Vendor:Library:Name:Version uniquely identifies every IP-XACT object[9][4]

**Views & Instantiations:**[9]

- **componentInstantiation:** RTL/netlist (language, moduleName, fileSetRef)
- **designInstantiation:** Hierarchical structure reference
- **designConfigurationInstantiation:** Design + configuration pairing

**File Sets:** Organize implementation files (verilogSource, vhdlSource, systemCSource) with logical library names[4][9]

### **4. Component Deep Dive**

#### **Ports**[9]

**Wire Ports:** Signal-level (in/out/inout/phantom)

- Vector ranges [msb:lsb]
- wireTypeDefs (reg, wire, std_logic)
- viewRef for language-specific types

**Transactional Ports:** TLM modeling

- transTypeDef (tlm_target_socket, tlm_initiator_socket)
- Protocol references

**Structured Ports (NEW in 2022):**[13][9]

- SystemVerilog interfaces with modports
- Struct/union compositions
- subPort hierarchy with isIO qualifier
- Packed/unpacked encoding

#### **Bus Interfaces**[4][9]

**Role Types:** Initiator (master), target (slave), system, mirroredInitiator, mirroredTarget

**portMaps:** Logical-to-physical port binding with bit slicing

**Memory Map Reference:** Target interfaces reference memoryMapRef

**Parameters:** Configurable protocol attributes (ADDR_WIDTH, DATA_WIDTH)

**Abstraction Types:** Multiple abstractions per interface (RTL vs TLM)

#### **Memory Maps**[13][4][9]

**Hierarchy:**

```
memoryMap
├── addressBlock (base, range, width)
│   ├── register (addressOffset, size, access)
│   │   └── field (bitOffset, bitWidth, accessPolicy)
│   └── registerFile (nested grouping)
├── bank (memory banking)
└── subspaceMap (address space mapping)
```

**Access Policies (NEW in 2022):**[13][9]

- Mode-dependent (TEST vs FUNCTIONAL)
- UVM access types: read-write, read-only, write-only, read-writeOnce, writeOnce
- modifiedWriteValue: oneToClear, oneToSet, oneToToggle, zeroToClear, zeroToSet, zeroToToggle, clear, set, modify

**Field Properties:**

- resets (value, mask)
- volatile, testable, reserved
- enumeration encoding
- fieldAccessPolicy with modeRef

**NEW 2022 Features:**[13][9]

**Field Aliasing:** `aliasOf` creates alternate access points to same storage[9]

**Field Broadcasting:** `broadcastTo` propagates writes to multiple fields[9]

**Field Mapping:** `fieldMap` maps register fields to hardware ports with mode conditions[13][9]

**Register Definition References:** `registerDefinitionRef` with typeDefinitions attribute[9]

#### **Address Spaces & Bridges**[4][9]

**addressSpace:** Initiator-side view

- range, width
- segments (memory mapping)
- Bus interface master references

**addressBlock/subspaceMap:** Create system memory map via bridge connections

### **5. Modes & Conditionality**

**Component Modes (NEW in 2022):**[13][9]

- User-defined operational states
- Port slice conditions: `$ipxact_port_value(portSliceRef)==value`
- Field slice conditions for register access
- Replaces 1685-2014 remapState and alternateGroup

**Mode References:**[9]

- memoryRemap (address map variants)
- alternateRegister (register variants)
- accessPolicy (mode-dependent access rights)
- fieldAccessPolicy
- fieldMap
- accessRestriction

**Conditionality Removal:**[13][9]

- IEEE 1685-2014 isPresent/conditional elements removed
- Backward compatibility via Accellera vendor extensions

### **6. Power Management (NEW in 2022)**[13][9]

**powerDomain:** Component-level power domain definitions

**powerDomainRef:** Port-to-power-domain binding

**powerDomainLinks:** Design-level domain mapping

- externalPowerDomainReference (design-level)
- internalPowerDomainReference (component-level)

**powerConstraints:** Port power supply requirements (wire/transactional)

**UPF Generation:** Automatic Unified Power Format output[9]

### **7. Advanced Features**

#### **Parameters & Configurability**[4][9]

**Types:** moduleParameter (HDL), configurable (user-settable)

**Attributes:**

- parameterId (unique reference)
- resolve (immediate/user/dependent)
- type (bit/string/bool/real/longint)
- choiceRef (enumerated values)

**configurableElementValues:** Instance-level parameter overrides in designs

**Parameter Expressions:** `$ipxact_expr(...)` for formula evaluation

#### **Tight Generator Interface (TGI)**[6][16][9]

**Purpose:** Language-neutral API for IP-XACT manipulation[6]

**Communication Protocols:**

- **SOAP:** XML messaging (legacy)
- **REST:** JSON/XML, stateless (NEW standard in 2022)[13][9]

**Object Model:** Handle-based (ID references)

**API Categories (2500+ calls):**[9]

- Getters (query metadata)
- Setters (modify/create)
- Navigation (traverse hierarchy)

**Example TGI Usage:**[16][9]

```python
tgi.createComponent(vlnv)
tgi.addComponentMemoryMap(compID, name)
tgi.addAddressBlockRegister(blockID, name, offset, size)
tgi.setRegisterFieldAliasOf(fieldID, targetField)
```

#### **Interconnections**[4][9]

**interconnection:** Bus interface connections

- Initiator-to-target or system group
- Multiple initiators via shared bus

**adHocConnection:** Direct port wiring (clock, reset, GPIO)

**hierConnection:** External port exposure

**monitorInterconnection:** Passive monitoring interfaces

#### **Verification Support**[9]

**HDL Paths:** Reference implementation nets/registers

- hdlPath for simulation
- pathName with vectors

**Assertions:** SVA/PSL constraint references

**Coverage:** UVM/OVM register model generation

### **8. Specialized Elements**

**Enumerations:**[9]

- Field value encoding (name:value pairs)
- usage attribute (read/write/read-write)

**Choices:** Parameter value constraints with enumeration

**Whitebox Elements:** Internal structure exposure

- whiteboxElementRefs for debugging

**Vendor Extensions:**[13][9]

- User-defined metadata preservation
- Accellera-specific backward compatibility extensions

### **9. Use Cases & Workflows**[17][9]

**IP Packaging:**[18]

1. Extract metadata from RTL
2. Create component with ports/interfaces
3. Define memory maps from register spec
4. Associate file sets with views
5. Package for delivery

**System Assembly:**[17]

1. Import component catalogs
2. Instantiate in design
3. Connect bus interfaces
4. Configure parameters
5. Generate integration RTL

**Register Generation:**[17][9]

- RTL register bank (APB/AXI decoders)
- Software headers (C/C++)
- UVM RAL models
- Documentation (HTML/PDF)

**Mixed-Abstraction Simulation:**[9]

- Design configuration selects views
- Abstractor instances bridge TLM/RTL
- Automated testbench assembly

### **10. Key Improvements in 2022 vs 2014**[19][13][9]

**Removed:** Conditionality (isPresent) for complexity reduction[9]

**Added:**[13][9]

- typeDefinitions top-level element
- Modes with runtime conditions
- Field aliasing (aliasOf) and broadcasting (broadcastTo)
- Field-to-port mapping (fieldMap)
- Structured ports (SV interfaces, structs, unions)
- Power domains and bindings
- REST transport for TGI
- Mode-dependent register access policies

**Enhanced:**[9]

- Parameterized register definitions
- Runtime configurable component parameters
- Analog/mixed-signal port properties

### **11. Semantic Consistency Rules**[9]

**Validation Requirements:**

- No overlapping registers in address blocks
- No multiple drivers on signals
- VLNV uniqueness constraints
- Port width matching on connections
- Parameter reference resolution
- Address space coverage verification

### **12. Integration with Other Standards**[9]

**SystemRDL:** Register import/export via PeakRDL-ipxact[20]

**UVM:** Register Abstraction Layer (RAL) generation[21]

**CMSIS-SVD:** ARM Cortex device descriptions

**IP-XACT to UPF:** Power intent generation[9]

**IEC 62014-4:2015:** Adopted IEEE 1685-2009 as international standard[2]

### **13. Tool Ecosystem**

**Open Source:** Kactus2 (graphical editor), SystemRDL-compiler[22][20]

**Commercial:** Agnisys IDesignSpec, Arteris IP registerbank generators, Synopsys Platform Architect[23][24][9]

**APIs:** TGI (Python/Tcl/Java), JAXB Java bindings[25]

### **14. XML Schema Structure**[26]

**Core Schemas:**

- abstractionDefinition.xsd
- abstractor.xsd
- busDefinition.xsd
- busInterface.xsd
- component.xsd
- design.xsd
- designConfiguration.xsd
- generatorChain.xsd
- catalog.xsd
- typeDefinitions.xsd (NEW)

**Supporting Schemas:** autoConfigure.xsd, commonStructures.xsd, file.xsd, identifier.xsd, memoryMap.xsd, model.xsd, port.xsd, constraints.xsd

**TGI Schemas:** Separate SOAP/REST message definitions

### **15. Best Practices**[17][4]

**Reusability:** Use typeDefinitions for common register templates[9]

**Parameterization:** Define configurableElements for IP flexibility[17]

**Hierarchy:** Group related components in libraries with VLNV namespace conventions

**Documentation:** Leverage displayName and description elements throughout

**Vendor Extensions:** Namespace user-defined metadata properly

**Version Control:** Track VLNV versions systematically

**Validation:** Run semantic consistency checks before IP release[9]

[1](https://www.accellera.org/downloads/standards/ip-xact)
[2](https://en.wikipedia.org/wiki/IP-XACT)
[3](https://ieeexplore.ieee.org/document/10054520)
[4](https://www.accellera.org/images/downloads/standards/ip-xact/IPXACT-2022_user_guide.pdf)
[5](https://resources.system-analysis.cadence.com/blog/overview-of-the-ieee-ip-xact-standard)
[6](https://www.agnisys.com/blog/simplify-soc-development-with-ip-xact-and-tgi/)
[7](https://www.agnisys.com/blog/role-of-ip-xact-standards-for-efficient-manufacturing-of-ips-and-socs/)
[8](https://www.design-reuse.com/news/202517940-new-ieee-standard-enables-creation-and-exchange-of-ip-in-automated-design-environments-/)
[9](https://journals.agh.edu.pl/csci/article/view/5964)
[10](https://standards.ieee.org/ieee/1685/10583/)
[11](https://www.accellera.org/activities/working-groups/ip-xact)
[12](https://www.icmc.usp.br/~vbonato/wiki/media/presentation/IP-XACT_XML_Schema.pdf)
[13](https://dvcon-proceedings.org/wp-content/uploads/What-is-new-in-IP-XACT-IEEE-Std.-1685-2022-Erwin-de-Kock.pdf)
[14](https://oulurepo.oulu.fi/bitstream/10024/9407/1/nbnfioulu-201709082870.pdf)
[15](https://www.accellera.org/images/downloads/standards/ip-xact/IP-XACT_User_Guide_2018-02-16.pdf)
[16](https://www.agnisys.com/blog/tight-generator-interface-support-in-soc-e/)
[17](https://dvcon.org/ip-xact-workshop-at-dvcon-us-2025)
[18](https://www.agnisys.com/blog/agnisys-getting-started-with-ip-xact-for-ip-design/)
[19](https://www.semiconductor-digest.com/whats-new-in-the-2022-ieee-ip-xact-standard-big-reveals-from-the-chair/)
[20](https://github.com/SystemRDL/PeakRDL-ipxact)
[21](https://www.semanticscholar.org/paper/d98ea49e0499da22535ae01f89f2255a8471d752)
[22](http://joss.theoj.org/papers/10.21105/joss.00151)
[23](https://www.agnisys.com/webinar/ip-xact-2022-whats-new-2/)
[24](https://www.synopsys.com/articles/design-verification-environment.html)
[25](https://github.com/dlmiles/java-schema-ipxact)
[26](http://www.spiritconsortium.org/XMLSchema/IPXACT/1685-2022/)
[27](https://josr-online.biomedcentral.com/articles/10.1186/s13018-025-06196-y)
[28](https://kce.fgov.be/sites/default/files/2025-05/KCE401NEED_assessment_famework_Report.pdf)
[29](https://wellcomeopenresearch.org/articles/9-133/v1)
[30](https://www.semanticscholar.org/paper/128991151439799df5e194518f71abcbbac1ae7f)
[31](http://journal.yiigle.com/LinkIn.do?linkin_type=DOI&DOI=10.3760/cma.j.cn112137-20250511-01152)
[32](http://journal.yiigle.com/LinkIn.do?linkin_type=DOI&DOI=10.3760/cma.j.cn112152-20250511-00215)
[33](https://www.explorationpub.com/Journals/eemd/Article/101428)
[34](https://academic.oup.com/jac/advance-article/doi/10.1093/jac/dkaf361/8264414)
[35](https://www.tandfonline.com/doi/full/10.1080/01676830.2025.2501656)
[36](https://quimicanova.sbq.org.br/audiencia_pdf.asp?aid2=9899&nomeArquivo=AG2025-0096.pdf)
[37](https://currentprotocols.onlinelibrary.wiley.com/doi/10.1002/cpz1.70018)
[38](https://www.science.org/doi/10.1126/sciadv.ads1584)
[39](https://www.mdpi.com/1424-8220/23/9/4376/pdf?version=1683181435)
[40](https://arxiv.org/pdf/2208.14478.pdf)
[41](http://arxiv.org/pdf/2401.14444.pdf)
[42](https://arxiv.org/abs/1611.03895)
[43](https://arxiv.org/pdf/2203.06384.pdf)
[44](https://www.worldscientific.com/doi/10.1142/S1793545822500171)
[45](https://www.mdpi.com/2305-6703/2/2/12/pdf?version=1651837046)
[46](https://pmc.ncbi.nlm.nih.gov/articles/PMC10656364/)
[47](https://pmc.ncbi.nlm.nih.gov/articles/PMC7090367/)
[48](https://pmc.ncbi.nlm.nih.gov/articles/PMC8526646/)
[49](https://pmc.ncbi.nlm.nih.gov/articles/PMC10276220/)
[50](https://www.accellera.org)
[51](https://developer.arm.com/documentation/ka005464/latest/)
[52](https://semiwiki.com/eda/336885-an-update-on-ip-xact-standard-2022/)
[53](https://ieeexplore.ieee.org/document/10873740/)
[54](https://dl.acm.org/doi/abs/10.1109/MDT.2006.104)
[55](https://www.accellera.org/images/downloads/standards/ip-xact/IPXACT-2014_Issues_Feb_2020.pdf)
[56](https://ieeexplore.ieee.org/xpl/RecentIssue.jsp?punumber=6898801)
[57](https://www.semanticscholar.org/paper/7351db1e65baf14b6281e161bbd5ff6d395f8749)
[58](https://www.semanticscholar.org/paper/dfa2fec3b2137d80514f998026cce8260a03beb8)
[59](https://www.semanticscholar.org/paper/ca35937fc90e85b79b165617c10a07f9097189b1)
[60](https://www.semanticscholar.org/paper/37f0521bc7d28f5d652cc4cb79d2d3f45dd8c107)
[61](http://ieeexplore.ieee.org/document/8049780/)
[62](http://ieeexplore.ieee.org/document/7392520/)
[63](http://ieeexplore.ieee.org/document/6416751/)
[64](https://www.semanticscholar.org/paper/476704955a1fcbaa17b2463285b063ce81bc902d)
[65](http://ieeexplore.ieee.org/document/6404176/)
[66](http://arxiv.org/pdf/2402.00218.pdf)
[67](https://arxiv.org/pdf/1707.06208.pdf)
[68](http://arxiv.org/pdf/2410.06083.pdf)
[69](http://arxiv.org/pdf/2501.11406.pdf)
[70](http://arxiv.org/pdf/2503.04022.pdf)
[71](https://arxiv.org/pdf/2307.03336.pdf)
[72](http://arxiv.org/pdf/1712.06013.pdf)
[73](https://www.scienceopen.com/document_file/c31532dd-c3c7-40aa-85a2-785867fe21f2/ScienceOpen/001_Pahl.pdf)
[74](http://arxiv.org/pdf/2311.18533.pdf)
[75](https://arxiv.org/ftp/arxiv/papers/1006/1006.2812.pdf)
[76](https://arxiv.org/pdf/2209.06546.pdf)
[77](https://www.mdpi.com/2079-8954/4/1/8/pdf?version=1453796752)
[78](https://arxiv.org/pdf/1709.01304.pdf)
[79](http://www.itcon.org/papers/2022_37-ITcon-Zahedi.pdf)
[80](https://arxiv.org/pdf/1601.06222.pdf)
[81](http://arxiv.org/pdf/2405.10308.pdf)
[82](https://archive.dvcon-europe.org/ip-xact-tutorial-and-industry-practices/)
[83](https://ieeexplore.ieee.org/iel7/10054518/10054519/10054520.pdf)
[84](https://dvcon-proceedings.org/wp-content/uploads/a-real-world-application-of-ip-xact-for-ip-packaging-bridging-the-usability-gap-presentation.pdf)
[85](https://www.cl.cam.ac.uk/research/srg/han/ACS-P35/documents/ipxact_d4_dec19.pdf)
[86](https://dvcon-proceedings.org/wp-content/uploads/Tutorial-IP-XACT-IEEE1685-from101-to-latest-info.pdf)
[87](https://cdn.standards.iteh.ai/samples/22324/0faed67acfa7403c81891fc8571d2c6b/IEC-62014-4-2015.pdf)
[88](https://integrationinsights.typepad.com/pdf/IP-XACT%20Usage%20Survey.pdf)
[89](https://ntnuopen.ntnu.no/ntnu-xmlui/bitstream/handle/11250/2457834/16594_FULLTEXT.pdf?sequence=1)
