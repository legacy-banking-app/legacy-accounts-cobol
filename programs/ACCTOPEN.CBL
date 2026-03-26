       IDENTIFICATION DIVISION.
       PROGRAM-ID.    ACCTOPEN.
       AUTHOR.        LEGACY-BANKING-TEAM.
       DATE-WRITTEN.  2020-01-15.
      *================================================================*
      * ACCTOPEN - Account Opening Program                             *
      * Accepts a full account record from SYSIN, validates that the   *
      * account does not already exist, and writes it to the master.   *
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
       01  WS-NEW-ACCOUNT-RECORD.
           05  WS-NEW-ACCT-NUMBER      PIC 9(10).
           05  WS-NEW-ACCT-TYPE        PIC X(2).
           05  WS-NEW-ACCT-BALANCE     PIC S9(11)V99.
           05  WS-NEW-ACCT-STATUS      PIC X(1).
           05  WS-NEW-ACCT-HOLDER      PIC X(40).
           05  WS-NEW-ACCT-OPEN-DT     PIC 9(8).
           05  WS-NEW-LAST-TRAN-DT     PIC 9(8).
           05  WS-NEW-FILLER           PIC X(4).

       PROCEDURE DIVISION.

      *----------------------------------------------------------------*
       0000-MAIN.
      *----------------------------------------------------------------*
           OPEN I-O ACCOUNT-FILE

           IF WS-ACCT-FILE-STATUS NOT = '00'
               DISPLAY 'ERROR OPENING ACCOUNT FILE: '
                   WS-ACCT-FILE-STATUS
               STOP RUN
           END-IF

           ACCEPT WS-NEW-ACCOUNT-RECORD FROM SYSIN

           MOVE WS-NEW-ACCT-NUMBER TO ACCOUNT-NUMBER

           READ ACCOUNT-FILE
               INVALID KEY
                   PERFORM 1000-WRITE-NEW-ACCOUNT
               NOT INVALID KEY
                   DISPLAY 'ACCOUNT ALREADY EXISTS: '
                       WS-NEW-ACCT-NUMBER
           END-READ

           CLOSE ACCOUNT-FILE

           STOP RUN.

      *----------------------------------------------------------------*
       1000-WRITE-NEW-ACCOUNT.
      *----------------------------------------------------------------*
           MOVE WS-NEW-ACCOUNT-RECORD TO ACCOUNT-RECORD
           WRITE ACCOUNT-RECORD

           IF WS-ACCT-FILE-STATUS = '00'
               DISPLAY 'ACCOUNT CREATED SUCCESSFULLY: '
                   WS-NEW-ACCT-NUMBER
           ELSE
               DISPLAY 'ERROR WRITING ACCOUNT RECORD: '
                   WS-ACCT-FILE-STATUS
           END-IF.
