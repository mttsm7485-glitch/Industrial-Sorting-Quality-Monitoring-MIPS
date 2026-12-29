# Industrial Sorting and Real-Time Quality Monitoring System

A console-based industrial quality-control simulation written in **MIPS Assembly** and designed to run in the **MARS MIPS simulator**. The project models a production-line inspection process by evaluating product measurements, classifying products, recording inspection results, and reporting quality statistics.

This is an academic software simulation. Measurements are entered manually rather than obtained from physical sensors. Quality statistics reflect the current session and are calculated when requested.

## Features

- Inspect products using three configurable measurement ranges.
- Classify products as accepted (Positive) or rejected (Negative).
- Preserve individual inspection results for temperature, volume, and weight.
- Store all products and maintain separate accepted and rejected product arrays.
- Display production statistics, remaining capacity, and overall quality percentage.
- Count failures independently for each measurement.
- Display all recorded products with their measurements and final classification.
- Prevent additions when the configured storage capacity is reached.
- Validate numeric menu selections.

## Menu

| Option | Function | Description |
| --- | --- | --- |
| 1 | Add New Product | Read three measurements, inspect the product, and store its results. |
| 2 | Show Statistics | Display product counts, remaining capacity, quality percentage, and failure counts. |
| 3 | Show All Products | Display product IDs, measurements, and final classifications. |
| 4 | Exit | End the program using the MIPS exit syscall. |

Quality calculation is integrated into Option 2 in the final four-option design.

## Inspection Rules

The default thresholds are defined in the `.data` section of the assembly source.

| Measurement | Minimum | Maximum |
| --- | ---: | ---: |
| Temperature | 20 | 40 |
| Volume | 40 | 60 |
| Weight | 90 | 110 |

Both endpoints are included. Measurement units are not enforced by the program.

Each measurement is assigned a binary inspection flag:

- `1` — within the allowed range.
- `0` — outside the allowed range.

A product is accepted only when **all three flags equal 1**. The final classification is calculated using bitwise AND:

```text
product_status = temperature_flag AND volume_flag AND weight_flag
```

For example, measurements of 30, 70, and 120 produce flags of 1, 0, and 0. The product is rejected because its volume and weight fail inspection.

All three measurements are checked, even when one measurement has already failed. This makes it possible to identify multiple failed characteristics of the same product.

## Quality Monitoring

The overall quality percentage is calculated as:

```text
Quality (%) = (Accepted Products × 100) / All Products
```

The calculation uses integer arithmetic. Fractional percentages are truncated rather than rounded. If no products have been recorded, the program displays 0% without performing division by zero.

The failure analysis scans the rejected-product array and counts temperature, volume, and weight failures separately. A single rejected product can contribute to more than one failure counter. Therefore, the sum of these counters may exceed the number of rejected products.

## Data Storage and Memory Layout

The system uses three arrays in the data segment.

| Array | Purpose | Allocated bytes |
| --- | --- | ---: |
| `all_product` | All inspected products | 3,200 |
| `pos_product` | Accepted products | 3,200 |
| `neg_product` | Rejected products | 3,200 |

Each product occupies eight 32-bit words (32 bytes). Each array can hold up to 100 records. Every inspected product is stored in the all-products array and in exactly one classification array.

### Product Record

| Byte offset | Field | Description |
| ---: | --- | --- |
| 0 | Product ID | Sequential ID, starting from 1 |
| 4 | Temperature | Entered temperature |
| 8 | Volume | Entered volume |
| 12 | Weight | Entered weight |
| 16 | Temperature flag | 1 = pass, 0 = fail |
| 20 | Volume flag | 1 = pass, 0 = fail |
| 24 | Weight flag | 1 = pass, 0 = fail |
| 28 | Product status | 1 = Positive, 0 = Negative |

The start address of a record is calculated using its zero-based array index.

```text
Record address = Array base address + (Index × 32)
```

The `sll` instruction with a shift amount of 5 implements multiplication by 32.

Three word-sized counters track the number of records in each array:

- `all_count`
- `pos_count`
- `neg_count`

The expected relationship is `all_count = pos_count + neg_count`. Capacity is checked before requesting a new product's measurements. Data is held in simulator memory and is not persisted across program resets.

## Program Structure

| Procedure | Type | Responsibility |
| --- | --- | --- |
| `check_product` | Non-leaf | Call the range checker for all three measurements, retain their flags, and combine them into the final status in `$v0`. |
| `check_range` | Leaf | Compare an input measurement against its lower and upper bounds and return 1 or 0 in `$v0`. |
| `store_product` | Leaf | Write the complete product record and update the appropriate counters and arrays. |
| `failure_analysis` | Leaf | Traverse rejected records and display the number of failures for each measurement. |
| `calculate_quality` | Leaf | Calculate the integer quality percentage in `$v1` and print the result. |

The range-checking procedure is reused for temperature, volume, and weight. Its arguments are passed through `$a0` (minimum), `$a1` (maximum), and `$a2` (measurement).

The non-leaf procedure saves and restores `$ra` on the stack before and after nested calls. Registers `$s1`–`$s3` hold the three measurements, and `$s4`–`$s6` hold their inspection flags. The latter are deliberately shared between the inspection and storage procedures using a project-specific register convention rather than a general-purpose ABI-compliant interface.

The implementation demonstrates conditional branches, loops, indexed memory access, stack operations, procedure calls, bitwise operations, and MIPS system calls.

## Getting Started

### Requirements

- MARS MIPS Assembly and Runtime Simulator.
- The project's MIPS assembly source file (`.asm`).
- A Java runtime compatible with the installed version of MARS, if required by that distribution.

### Running the Program

1. Open MARS.
2. Open the project's assembly source using **File → Open**. If the source is saved as a text file, save a copy with the `.asm` extension first.
3. Ensure **Delayed Branching** is disabled in the simulator settings. The current implementation assumes immediate branch and jump behavior.
4. Assemble the program using **Run → Assemble**.
5. Start execution using **Run → Go**.
6. Enter menu selections and integer measurements in the **Run I/O** console.
7. Select Option 4 to terminate the program.

The program does not require external hardware or external data files.

## Example

The following mixed dataset illustrates how inspection works with the default thresholds.

| Product | Temperature | Volume | Weight | Classification | Failed measurements |
| ---: | ---: | ---: | ---: | --- | --- |
| 1 | 30 | 50 | 100 | Positive | None |
| 2 | 50 | 50 | 100 | Negative | Temperature |
| 3 | 30 | 70 | 120 | Negative | Volume, weight |
| 4 | 50 | 70 | 120 | Negative | Temperature, volume, weight |
| 5 | 20 | 40 | 90 | Positive | None |

Selecting Option 2 produces the following statistics for this dataset (formatting normalized for readability):

```text
All Products: 5
Positive Products: 2
Negative Products: 3
Remaining Capacity: 95
Quality: 40%
Temperature Failures: 2
Volume Failures: 2
Weight Failures: 2
```

## Testing and Verification

The project was manually tested during development in MARS. The table summarizes the documented test cases and reported outcomes from the development conversation. It does not represent an automated test suite or an independent rerun.

| Test case | Expected behavior | Evidence / status |
| --- | --- | --- |
| Mixed dataset (5 products) | 2 accepted, 3 rejected, 40% quality, 95 remaining slots; 2 failures of each measurement | Confirmed by shared console output |
| Empty dataset | 0 products, 0% quality, 100 remaining slots, no failures | Confirmed by shared console output |
| All-positive dataset (3 products) | 3 accepted, 100% quality, 97 remaining slots, no failures | Confirmed by shared console output |
| All-negative dataset (4 products) | 4 rejected, 0% quality, 96 remaining slots; 2 failures of each measurement | Confirmed by shared console output |
| Storage-capacity guard | With the capacity temporarily reduced to 1, a second addition is blocked and remaining capacity is 0 | Confirmed using the reduced-capacity configuration |
| Invalid menu selection | Reject selection 100, display a warning, and return to the menu | Confirmed by shared console output |
| Display all products | Display recorded IDs, measurements, and Positive/Negative classifications | Reported successful by the developer; exact output not independently verified |

### Reproducible Boundary Cases

These inputs can be used to verify the inclusive thresholds and rejection logic.

| Temperature | Volume | Weight | Expected status |
| ---: | ---: | ---: | --- |
| 20 | 40 | 90 | Positive |
| 40 | 60 | 110 | Positive |
| 19 | 50 | 100 | Negative |
| 30 | 61 | 100 | Negative |
| 30 | 50 | 111 | Negative |
| 41 | 39 | 89 | Negative |

This table specifies expected outcomes for reproduction; it does not claim that every row was separately verified by a recorded test.

### Test Coverage Limits

- The full 100-record capacity was not exercised in the documented capacity test. That test used a temporary limit of one product. The intended release configuration uses 100 for both the storage guard and remaining-capacity calculation; verify both constants before running the release source.
- The invalid-input test demonstrated rejection of menu selection 100. Other invalid integers and nonnumeric input were not exhaustively tested.
- The final exit path is implemented, but a separate final-version exit test was not documented.
- No automated tests, performance benchmarks, external hardware tests, or independent verification were performed.

## Known Limitations

- Inputs are integers. Text and decimal inputs are not explicitly validated before the integer-read syscall and may cause simulator input errors.
- Capacity is fixed at 100 products per session in the intended configuration.
- Quality percentages use integer precision.
- Records are not saved to disk when the program exits or is reset.
- Individual failure flags are retained in memory, but the all-products display currently shows only measurement values and overall classification. Failure totals are available through statistics.
- Quality is calculated on demand, not continuously or from physical sensor readings.
- The program targets MARS with delayed branching disabled; portability to other MIPS environments has not been verified.

## Learning Objectives

This project applies MIPS Assembly programming to a simulated industrial inspection workflow, including:

- Register management and data-segment organization.
- Inclusive range validation and conditional branching.
- Leaf and non-leaf procedures, and return-address preservation.
- Array traversal and structured record storage.
- Arithmetic and logical operations for quality monitoring.
- Manual testing of normal, boundary, and error-handling scenarios.
## Contributors

- Mutasim Kareem
- Hala Beik
