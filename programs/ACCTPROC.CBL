       IDENTIFICATION DIVISION.
       PROGRAM-ID.    ACCTPROC.
       AUTHOR.        LEGACY-BANKING-TEAM.
       DATE-WRITTEN.  2020-01-15.
      *================================================================*
      * ACCTPROC - Account Transaction Processing Program              *
      * Reads transactions from ACCT-INPUT, validates them, applies    *
      * them to ACCT-MASTER, and writes results to ACCT-OUTPUT.        *
      *================================================================*

       ENVIRONMENT DIVISION.

       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TRANSACTION-FILE
               ASSIGN TO 'ACCT-INPUT.dat'
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-TRAN-FILE-STATUS.

           SELECT ACCOUNT-FILE
               ASSIGN TO 'ACCT-MASTER.dat'
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS ACCOUNT-NUMBER
               FILE STATUS IS WS-ACCT-FILE-STATUS.

           SELECT OUTPUT-FILE
               ASSIGN TO 'ACCT-OUTPUT.dat'
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-OUT-FILE-STATUS.

       DATA DIVISION.

       FILE SECTION.

       FD  TRANSACTION-FILE
           RECORDING MODE IS F
           RECORD CONTAINS 62 CHARACTERS.
           COPY TRANSACTION.

       FD  ACCOUNT-FILE
           RECORDING MODE IS F
           RECORD CONTAINS 87 CHARACTERS.
           COPY ACCOUNT.

       FD  OUTPUT-FILE
           RECORDING MODE IS F
           RECORD CONTAINS 100 CHARACTERS.
       01  OUTPUT-RECORD                PIC X(100).

       WORKING-STORAGE SECTION.

       01  WS-EOF-FLAG                  PIC X(1) VALUE 'N'.
           88  EOF                      VALUE 'Y'.

       01  WS-RETURN-CODE               PIC 9(4) VALUE 0.
       01  WS-ERROR-MESSAGE             PIC X(80) VALUE SPACES.
       01  WS-TRANSACTION-COUNT         PIC 9(6) VALUE 0.
       01  WS-REJECTION-COUNT           PIC 9(6) VALUE 0.

       01  WS-TRAN-FILE-STATUS          PIC X(2) VALUE SPACES.
       01  WS-ACCT-FILE-STATUS          PIC X(2) VALUE SPACES.
       01  WS-OUT-FILE-STATUS           PIC X(2) VALUE SPACES.

       01  WS-OUTPUT-RECORD.
           05  WS-OUT-TRAN-ID           PIC 9(12).
           05  WS-OUT-ACCT-NO           PIC 9(10).
           05  WS-OUT-STATUS            PIC X(10).
           05  WS-OUT-MESSAGE           PIC X(68).

       PROCEDURE DIVISION.

      *----------------------------------------------------------------*
       0000-MAIN.
      *----------------------------------------------------------------*
           PERFORM 1000-OPEN-FILES
           PERFORM 2000-PROCESS-TRANSACTIONS
               UNTIL EOF
           PERFORM 9000-CLOSE-FILES

           DISPLAY 'ACCTPROC COMPLETE. TRANSACTIONS: '
               WS-TRANSACTION-COUNT
               ' REJECTIONS: ' WS-REJECTION-COUNT

           STOP RUN.

      *----------------------------------------------------------------*
       1000-OPEN-FILES.
      *----------------------------------------------------------------*
           OPEN INPUT  TRANSACTION-FILE
           OPEN I-O    ACCOUNT-FILE
           OPEN OUTPUT OUTPUT-FILE

           IF WS-TRAN-FILE-STATUS NOT = '00'
               DISPLAY 'ERROR OPENING TRANSACTION FILE: '
                   WS-TRAN-FILE-STATUS
               MOVE 12 TO WS-RETURN-CODE
               STOP RUN
           END-IF

           IF WS-ACCT-FILE-STATUS NOT = '00'
               DISPLAY 'ERROR OPENING ACCOUNT FILE: '
                   WS-ACCT-FILE-STATUS
               MOVE 12 TO WS-RETURN-CODE
               STOP RUN
           END-IF

           IF WS-OUT-FILE-STATUS NOT = '00'
               DISPLAY 'ERROR OPENING OUTPUT FILE: '
                   WS-OUT-FILE-STATUS
               MOVE 12 TO WS-RETURN-CODE
               STOP RUN
           END-IF.

      *----------------------------------------------------------------*
       2000-PROCESS-TRANSACTIONS.
      *----------------------------------------------------------------*
           READ TRANSACTION-FILE
               AT END
                   SET EOF TO TRUE
               NOT AT END
                   ADD 1 TO WS-TRANSACTION-COUNT
                   PERFORM 2100-VALIDATE-AND-ROUTE
           END-READ.

      *----------------------------------------------------------------*
       2100-VALIDATE-AND-ROUTE.
      *----------------------------------------------------------------*
           MOVE SPACES TO WS-ERROR-MESSAGE

           IF TRANSACTION-AMOUNT NOT > 0
               MOVE 'INVALID AMOUNT: MUST BE GREATER THAN ZERO'
                   TO WS-ERROR-MESSAGE
               PERFORM 3100-WRITE-REJECTED
               GO TO 2100-EXIT
           END-IF

           MOVE TRANSACTION-ACCT-NO TO ACCOUNT-NUMBER
           READ ACCOUNT-FILE
               INVALID KEY
                   MOVE 'ACCOUNT NOT FOUND'
                       TO WS-ERROR-MESSAGE
                   PERFORM 3100-WRITE-REJECTED
                   GO TO 2100-EXIT
           END-READ

           IF NOT ACTIVE
               MOVE 'ACCOUNT IS NOT ACTIVE'
                   TO WS-ERROR-MESSAGE
               PERFORM 3100-WRITE-REJECTED
               GO TO 2100-EXIT
           END-IF

           PERFORM 2200-APPLY-TRANSACTION.

       2100-EXIT.
           EXIT.

      *----------------------------------------------------------------*
       2200-APPLY-TRANSACTION.
      *----------------------------------------------------------------*
           EVALUATE TRUE
               WHEN DEPOSIT
                   ADD TRANSACTION-AMOUNT TO ACCOUNT-BALANCE
                   REWRITE ACCOUNT-RECORD
                   PERFORM 3000-WRITE-COMPLETED

               WHEN WITHDRAWAL
                   IF TRANSACTION-AMOUNT > ACCOUNT-BALANCE
                       MOVE 'INSUFFICIENT FUNDS FOR WITHDRAWAL'
                           TO WS-ERROR-MESSAGE
                       PERFORM 3100-WRITE-REJECTED
                   ELSE
                       SUBTRACT TRANSACTION-AMOUNT
                           FROM ACCOUNT-BALANCE
                       REWRITE ACCOUNT-RECORD
                       PERFORM 3000-WRITE-COMPLETED
                   END-IF

               WHEN TRANSFER
                   PERFORM 2300-PROCESS-TRANSFER

               WHEN OTHER
                   MOVE 'UNKNOWN TRANSACTION TYPE'
                       TO WS-ERROR-MESSAGE
                   PERFORM 3100-WRITE-REJECTED
           END-EVALUATE.

      *----------------------------------------------------------------*
       2300-PROCESS-TRANSFER.
      *----------------------------------------------------------------*
           MOVE 'TRANSFER-NOT-IMPL' TO WS-ERROR-MESSAGE
           PERFORM 3100-WRITE-REJECTED.

      *----------------------------------------------------------------*
       3000-WRITE-COMPLETED.
      *----------------------------------------------------------------*
           MOVE TRANSACTION-ID     TO WS-OUT-TRAN-ID
           MOVE TRANSACTION-ACCT-NO TO WS-OUT-ACCT-NO
           MOVE 'COMPLETED'        TO WS-OUT-STATUS
           MOVE SPACES             TO WS-OUT-MESSAGE
           WRITE OUTPUT-RECORD FROM WS-OUTPUT-RECORD.

      *----------------------------------------------------------------*
       3100-WRITE-REJECTED.
      *----------------------------------------------------------------*
           ADD 1 TO WS-REJECTION-COUNT
           MOVE TRANSACTION-ID     TO WS-OUT-TRAN-ID
           MOVE TRANSACTION-ACCT-NO TO WS-OUT-ACCT-NO
           MOVE 'REJECTED'         TO WS-OUT-STATUS
           MOVE WS-ERROR-MESSAGE   TO WS-OUT-MESSAGE
           WRITE OUTPUT-RECORD FROM WS-OUTPUT-RECORD.

      *----------------------------------------------------------------*
       9000-CLOSE-FILES.
      *----------------------------------------------------------------*
           CLOSE TRANSACTION-FILE
           CLOSE ACCOUNT-FILE
           CLOSE OUTPUT-FILE.
