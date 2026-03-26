       IDENTIFICATION DIVISION.
       PROGRAM-ID.    ACCTBAL.
       AUTHOR.        LEGACY-BANKING-TEAM.
       DATE-WRITTEN.  2020-01-15.
      *================================================================*
      * ACCTBAL - Account Balance Inquiry Program                      *
      * Accepts an account number from SYSIN, reads the account        *
      * master file, and displays the balance and status.              *
      *================================================================*

       ENVIRONMENT DIVISION.

       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCOUNT-FILE
               ASSIGN TO 'ACCT-MASTER.dat'
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS ACCOUNT-NUMBER
               FILE STATUS IS WS-ACCT-FILE-STATUS.

       DATA DIVISION.

       FILE SECTION.

       FD  ACCOUNT-FILE
           RECORDING MODE IS F
           RECORD CONTAINS 87 CHARACTERS.
           COPY ACCOUNT.

       WORKING-STORAGE SECTION.

       01  WS-ACCT-FILE-STATUS         PIC X(2) VALUE SPACES.
       01  WS-INPUT-ACCT-NO            PIC 9(10) VALUE ZEROS.

       PROCEDURE DIVISION.

      *----------------------------------------------------------------*
       0000-MAIN.
      *----------------------------------------------------------------*
           OPEN INPUT ACCOUNT-FILE

           IF WS-ACCT-FILE-STATUS NOT = '00'
               DISPLAY 'ERROR OPENING ACCOUNT FILE: '
                   WS-ACCT-FILE-STATUS
               STOP RUN
           END-IF

           ACCEPT WS-INPUT-ACCT-NO FROM SYSIN

           MOVE WS-INPUT-ACCT-NO TO ACCOUNT-NUMBER

           READ ACCOUNT-FILE
               INVALID KEY
                   DISPLAY 'ACCOUNT NOT FOUND: '
                       WS-INPUT-ACCT-NO
               NOT INVALID KEY
                   DISPLAY '=================================='
                   DISPLAY 'ACCOUNT NUMBER:  ' ACCOUNT-NUMBER
                   DISPLAY 'ACCOUNT TYPE:    ' ACCOUNT-TYPE
                   DISPLAY 'ACCOUNT BALANCE: ' ACCOUNT-BALANCE
                   DISPLAY 'ACCOUNT STATUS:  ' ACCOUNT-STATUS
                   DISPLAY 'HOLDER NAME:     ' ACCOUNT-HOLDER-NAME
                   DISPLAY 'OPEN DATE:       ' ACCOUNT-OPEN-DATE
                   DISPLAY 'LAST TRANS DATE: ' LAST-TRANSACTION-DT
                   DISPLAY '=================================='
           END-READ

           CLOSE ACCOUNT-FILE

           STOP RUN.
