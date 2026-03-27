       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTVAL.
      *
      * Account number validation utility.
      * NOTE: This program does not use ACCOUNT.CPY.
      * Working storage is declared locally.
      * Written 2009 - B. HENDERSON
      *
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ACCOUNT-NO            PIC 9(10).
       01  WS-INPUT-ACCOUNT         PIC X(10).
       01  WS-VALID-FLAG            PIC X(1) VALUE 'N'.
           88  VALID-ACCOUNT        VALUE 'Y'.
           88  INVALID-ACCOUNT      VALUE 'N'.
       01  WS-DIGIT-CHECK           PIC 9(1).
       01  WS-INDEX                 PIC 9(2).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-INPUT-ACCOUNT FROM SYSIN
           PERFORM 1000-VALIDATE-FORMAT
           IF VALID-ACCOUNT
               DISPLAY 'ACCOUNT ' WS-INPUT-ACCOUNT ' IS VALID'
           ELSE
               DISPLAY 'INVALID ACCOUNT NUMBER FORMAT'
           END-IF
           STOP RUN.

       1000-VALIDATE-FORMAT.
           MOVE 'Y' TO WS-VALID-FLAG
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 10
               MOVE WS-INPUT-ACCOUNT(WS-INDEX:1) TO WS-DIGIT-CHECK
               IF WS-DIGIT-CHECK NOT NUMERIC
                   MOVE 'N' TO WS-VALID-FLAG
               END-IF
           END-PERFORM.
