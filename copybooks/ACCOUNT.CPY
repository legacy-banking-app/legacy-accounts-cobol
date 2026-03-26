      *================================================================*
      * ACCOUNT.CPY - Account master record layout                     *
      * Used by: ACCTPROC, ACCTBAL, ACCTOPEN                           *
      * Referenced by: banking-java-gateway AccountCobolAdapter        *
      *   ACCOUNT-NUMBER      -> accountNumber      (PIC 9(10) = 10)   *
      *   ACCOUNT-BALANCE     -> accountBalance     (PIC S9(11)V99)    *
      *   ACCOUNT-HOLDER-NAME -> accountHolderName  (PIC X(40))        *
      *================================================================*
       01  ACCOUNT-RECORD.
           05  ACCOUNT-NUMBER           PIC 9(10).
           05  ACCOUNT-TYPE             PIC X(2).
               88  CHECKING             VALUE 'CH'.
               88  SAVINGS              VALUE 'SV'.
           05  ACCOUNT-BALANCE          PIC S9(11)V99.
           05  ACCOUNT-STATUS           PIC X(1).
               88  ACTIVE               VALUE 'A'.
               88  CLOSED               VALUE 'C'.
               88  FROZEN               VALUE 'F'.
           05  ACCOUNT-HOLDER-NAME      PIC X(40).
           05  ACCOUNT-OPEN-DATE        PIC 9(8).
           05  LAST-TRANSACTION-DT      PIC 9(8).
           05  FILLER                   PIC X(4).
