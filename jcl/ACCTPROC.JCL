//ACCTPROC JOB (ACCT),'ACCT PROCESSING',
//             CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*
//*================================================================*
//* ACCTPROC - Account Transaction Processing                      *
//* Reads transactions, validates, and applies to master file      *
//*================================================================*
//*
//STEP01   EXEC PGM=ACCTPROC
//STEPLIB  DD  DSN=LEGACY.BANKING.LOADLIB,DISP=SHR
//*
//TRANSACTION-FILE DD DSN=LEGACY.BANKING.ACCT.INPUT,
//             DISP=SHR,
//             DCB=(RECFM=FB,LRECL=62,BLKSIZE=6200)
//*
//ACCOUNT-FILE DD DSN=LEGACY.BANKING.ACCT.MASTER,
//             DISP=OLD,
//             DCB=(RECFM=FB,LRECL=87,BLKSIZE=8700)
//*
//OUTPUT-FILE  DD DSN=LEGACY.BANKING.ACCT.OUTPUT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(5,5),RLSE),
//             DCB=(RECFM=FB,LRECL=100,BLKSIZE=10000)
//*
//SYSOUT   DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//
