      *================================================================*
      * TRANSACTION.CPY - Transaction record layout                    *
      * Used by: ACCTPROC                                              *
      * Referenced by: banking-java-gateway AccountCobolAdapter        *
      *   TRANSACTION-ID     -> transactionId  (PIC 9(12) = 12)        *
      *   TRANSACTION-AMOUNT -> amount         (PIC S9(9)V99 = 13)     *
      *   TRANSACTION-TYPE   -> transactionType (PIC X(3) = 3)         *
      *================================================================*
       01  TRANSACTION-RECORD.
           05  TRANSACTION-ID           PIC 9(12).
           05  TRANSACTION-ACCT-NO      PIC 9(10).
           05  TRANSACTION-TYPE         PIC X(3).
               88  DEPOSIT              VALUE 'DEP'.
               88  WITHDRAWAL           VALUE 'WDR'.
               88  TRANSFER             VALUE 'TRF'.
           05  TRANSACTION-AMOUNT       PIC S9(9)V99.
           05  TRANSACTION-DATE         PIC 9(8).
           05  TRANSACTION-TIME         PIC 9(6).
           05  TRANSACTION-STATUS       PIC X(1).
               88  PENDING              VALUE 'P'.
               88  COMPLETED            VALUE 'C'.
               88  REJECTED             VALUE 'R'.
           05  FILLER                   PIC X(9).
