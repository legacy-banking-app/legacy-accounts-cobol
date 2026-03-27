# legacy-accounts-cobol

Mainframe COBOL account processing system for the Legacy Banking Application.

## Overview

This repository contains the core COBOL programs that handle account master file operations on the mainframe, including transaction processing, balance inquiries, and account opening. These programs have been in production since the early 2000s and process batch account transactions nightly.

## Repository Structure

```
legacy-accounts-cobol/
├── copybooks/          # Shared record layouts (COPY members)
│   ├── ACCOUNT.CPY         # Account master record layout (87-byte fixed)
│   └── TRANSACTION.CPY     # Transaction record layout (62-byte fixed)
├── programs/           # COBOL source programs
│   ├── ACCTPROC.CBL        # Main transaction processing batch program
│   ├── ACCTBAL.CBL         # Account balance inquiry program
│   └── ACCTOPEN.CBL        # Account opening program
├── data/               # Data files
│   ├── ACCT-MASTER.dat     # Account master file (indexed)
│   ├── ACCT-INPUT.dat      # Transaction input file (sequential)
│   └── ACCT-OUTPUT.dat     # Processing results output file
└── jcl/                # JCL job control
    └── ACCTPROC.JCL        # JCL to execute ACCTPROC batch processing
```

## Role in the Migration

This legacy COBOL system is being **bridged to a modern Java/Kafka architecture** as part of the banking platform modernization effort. Rather than a full rewrite, the migration follows a strangler-fig pattern:

1. **COBOL programs** continue to run on the mainframe for batch processing
2. **`banking-java-gateway`** acts as a bridge, translating between COBOL fixed-width records and Java domain objects
3. **Kafka** provides the event backbone for real-time transaction processing alongside the batch system

## Java Gateway Integration

The `AccountCobolAdapter.java` class in the `banking-java-gateway` repository directly references the field layouts defined in the COBOL copybooks:

- **`ACCOUNT.CPY`** field widths are mirrored as constants in:
  `banking-java-gateway/src/main/java/com/legacy/banking/bridge/AccountCobolAdapter.java`

  | COBOL Field            | Java Constant          | PIC Clause     | Width |
  |------------------------|------------------------|----------------|-------|
  | `ACCOUNT-NUMBER`       | `accountNumber`        | `PIC 9(10)`    | 10    |
  | `ACCOUNT-BALANCE`      | `accountBalance`       | `PIC S9(11)V99`| 14    |
  | `ACCOUNT-HOLDER-NAME`  | `accountHolderName`    | `PIC X(40)`    | 40    |

- **`TRANSACTION.CPY`** field widths are mirrored similarly:

  | COBOL Field            | Java Constant          | PIC Clause     | Width |
  |------------------------|------------------------|----------------|-------|
  | `TRANSACTION-ID`       | `transactionId`        | `PIC 9(12)`    | 12    |
  | `TRANSACTION-AMOUNT`   | `amount`               | `PIC S9(9)V99` | 12    |
  | `TRANSACTION-TYPE`     | `transactionType`      | `PIC X(3)`     | 3     |

> **⚠️ Important:** Any changes to the COBOL copybook field widths **must** be synchronized with the corresponding Java constants in `AccountCobolAdapter.java`. A mismatch will cause silent data corruption in the bridge layer.

## Programs

### ACCTPROC.CBL
Main batch transaction processor. Reads transactions from `ACCT-INPUT.dat`, validates each against the account master, applies deposits/withdrawals, and writes results to `ACCT-OUTPUT.dat`. Transfer transactions are currently stubbed (`TRANSFER-NOT-IMPL`).

### ACCTBAL.CBL
Interactive balance inquiry. Accepts an account number from SYSIN and displays the account balance, status, and holder information.

### ACCTOPEN.CBL
Account opening utility. Accepts a full account record from SYSIN, validates that the account number does not already exist, and writes the new record to the master file.

### ACCTVAL.CBL
Account number validation utility. Accepts an account number from SYSIN and checks that each character is numeric.

> **⚠️ Warning:** `ACCTVAL.CBL` does **not** use `ACCOUNT.CPY`. It declares its own `WS-ACCOUNT-NO PIC 9(10)` in working storage. If the account number field width changes in `ACCOUNT.CPY`, `ACCTVAL.CBL` must be updated **manually**.

## Field width cross-references

The following external files depend on field widths defined in this repo's copybooks:

| Field | PIC Clause | Dependent file | Repo |
|---|---|---|---|
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `AccountCobolAdapter.java` | `banking-java-gateway` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `AccountTransaction.java` `@Size(min=10, max=10)` | `banking-java-gateway` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `openapi.yaml` `maxLength: 10` | `banking-java-gateway` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `application.yml` `number-length: 10` | `banking-java-gateway` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `AccountTransactionEvent.avsc` `accountNumber` | `banking-kafka-schemas` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `accountSchemas.ts` `.length(10)` | `banking-web-ui` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `accountUtils.ts` `ACCOUNT_NUMBER_LENGTH = 10` | `banking-web-ui` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `account.py` `len(v) != 10` | `banking-notifications-service` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `account_utils.py` `ACCOUNT_NUMBER_LENGTH = 10` | `banking-notifications-service` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `variables.tf` `account_number_length = 10` | `banking-infrastructure` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `V1__init_schema.sql` `CHAR(10)` | `banking-infrastructure` |
| `ACCOUNT-NUMBER` | `PIC 9(10)` | `ACCTVAL.CBL` `PIC 9(10)` (hardcoded) | `legacy-accounts-cobol` |
| `ACCOUNT-BALANCE` | `PIC S9(11)V99` | `AccountCobolAdapter.java` | `banking-java-gateway` |
| `ACCOUNT-HOLDER-NAME` | `PIC X(40)` | `AccountCobolAdapter.java` | `banking-java-gateway` |
| `TRANSACTION-ID` | `PIC 9(12)` | `AccountCobolAdapter.java` | `banking-java-gateway` |
| `TRANSACTION-AMOUNT` | `PIC S9(9)V99` | `AccountCobolAdapter.java` | `banking-java-gateway` |
