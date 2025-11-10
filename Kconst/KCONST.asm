DATA SEGMENT PARA PUBLIC 'DATA'
TEXT1 DB 'Press A for automatic or I for interactive$'

INNR DB 7 DUP (0)
TEXTNR DB 'Enter a 4 digit number: $'

AUX DB 4 DUP (0)

TEMPLT DB '0000 - 0000 = 0000$'

TEXT3 DB 'Iterations: 0$'
TEXT4 DB 'Wrong input, try again:$'
TEXT5 DB '0000 0',10,'$'

ATTR_NORMAL DW  0000H
FILE_NAME       DB  'outk.txt',0
ADR_FILE_NAME   DW  FILE_NAME
READ_WRITE      DB  02H

HAND 		    DW 0

SMPL DW 0

DATA ENDS

SCR MACRO VAR		;Macro that writes on the output the string in VAR and also writes a newline
	MOV AH, 09h
	LEA DX, VAR
	INT 21h
	MOV AH, 02h
	MOV DL, 10
	INT 21h
ENDM


CODE SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CODE, DS:DATA


;----------------------------------------- MAIN PROCEDURE -----------------------------------------------

MAIN PROC FAR


PUSH DS
XOR AX,AX
PUSH AX
MOV AX,DATA
MOV DS,AX


SCR TEXT1			; The user is asked for input in order to choose between Interactive and Automatic modes

BEGN:

MOV AH, 01h
INT 21h


CMP AL, 'i' 	; If the input is 'i' the code for Interactive mode will be executed
JNZ NOTI
		;-------INTERACTIVE MODE-------

CALL CIT	; Takes a 4 digit nr from input and places its value in AX

MOV CX, 0	; CX is used to count the nr of iterations, and its value is saved on the stack
PUSH CX

MLP:		;Here begins the main loop for the interactive mode

CALL SORT	; AX is sorted in descending order
CALL INVRS	; its inverse is placed on BX

CALL ABSDIF ; AX hold the bigger nr, BX the smaller one and DX their difference

PUSH DX
PUSH BX

MOV BX, 3		;AX(the bigger nr) is placed in the template
CALL SETTMP

POP BX
MOV AX, BX		;BX(the smaller nr) is placed in the template
MOV BX, 10
CALL SETTMP

POP DX		;DX(the difference) is placed in the template
MOV AX, DX
PUSH DX
MOV BX, 17
CALL SETTMP

MOV AH, 09h		;The template is written to the output followed by a newline
	INT 21h
	MOV AH, 02h
	MOV DL, 10
	INT 21h

POP DX
MOV AX, DX		;The difference is placed in AX

POP CX
ADD CX, 1		;The iteration counter is incremented
PUSH CX

CMP AX, 6174	;If the difference is not Kaprekar's Constant the main loop is done again and so on...until it reaches the Constant
JNZ CHCK
JMP SKIPF

CHCK:
CMP AX, 0
JNZ MLP


SKIPF:		;If Kaprekar's Constant is reached, the nr of iterations is written to the output
POP CX

ADD CX, '0'
MOV TEXT3[12], CL
SCR TEXT3


JMP DONE		;Jumps to the end of the procedure


NOTI:
CMP AL, 'a'		; If the input is 'a' the code for Automatic mode will be executed
JNZ NOTA
		;-------AUTOMATIC MODE-------

MOV AH, 3CH
    XOR CX, CX			;The file with the name OUTK.txt is created
    OR CX, ATTR_NORMAL
    MOV DX, ADR_FILE_NAME
    INT 21H

CALL WIF		;File is opened
MOV HAND, BX	;Handle is saved in HAND variable

MMLP2:		
MOV AX, SMPL	; AX recieves the value stored in SMPL, using it to reach Kaprekar's Constant

MOV CX, 0		; CX is used to count the nr of iterations, and its value is saved on the stack
PUSH CX

MLP2:		; The loop for finding Kaprekar's constant and the nr of iterations to reach it
CALL SORT	; AX is sorted in descending order
CALL INVRS	; its inverse is placed on BX

CALL ABSDIF ;The difference is placed in DX

MOV AX, DX

POP CX
ADD CX, 1 	;The iteration counter is incremented
PUSH CX

CMP AX, 6174 	;If the difference is not Kaprekar's Constant the loop is done again and so on...until it reaches the Constant
JNZ CHCK2
JMP SKIPF2
	
CHCK2:		
CMP AX, 0
JNZ MLP2


SKIPF2: 		;Kaprekar's Constant is reached
POP CX

ADD CX, '0'
MOV TEXT5[5], CL

PUSH CX

MOV AX, SMPL	; The nr for which we reached the constant and the nr of iterations is taken digit by digit, each converted into ascii
MOV BX, 10 		; and placed into a template at TEXT5
MOV CX, 4	
MOV SI, 3

NEXT5:
	XOR DX, DX
	DIV BX
	ADD DX, '0'
	MOV TEXT5[SI], DL
	DEC SI
LOOP NEXT5

POP CX

MOV BX, HAND	;The template is written to the file 	
LEA DX, TEXT5
MOV AH, 40H
    MOV CX, 7
    INT 21H

ADD SMPL, 1		;SMPL is incremented, and repeats all the previous steps until it reaches 10 thousand, that is when it stops and closes the files
CMP SMPL, 10000
JNZ MMLP2


    MOV AH, 3EH ; Closes file
    INT 21H

JMP DONE

NOTA:			;if neither 'a' nor 'i' are inputted, an error message is printed and the user is asked for again for input
SCR TEXT4
JMP BEGN

DONE:			;the end of the main procedure

RET
MAIN ENDP

;----------------------------------------- CIT PROCEDURE -----------------------------------------------

CIT PROC NEAR			;This procedure reads a 4 digit number from the input and puts its value into AX
	
RETRY:				

	SCR TEXTNR			;Input is requested and the destination INNR is set for reading a 4 digit nr

	MOV INNR[0], 5
	LEA DX, INNR
	MOV AH, 0Ah
	INT 21h
	
	XOR AX, AX			;This part transfers the nr from INNR to AX
	MOV BX, 10
	MOV CX, 4
	MOV SI, 2

	NEXT:					
		CMP INNR[SI], '0'		;Checks if the inputed digits are valid, if not, it jumps back to the start of the procedure and asks again
		JB RETRY
		CMP INNR[SI], '9'
		JA RETRY
		
		SUB INNR[SI], '0'		;Converts the ascii value into the proper value	
		MUL BX			;Multiplies AX with 10 and adds each digit, thus reconstructing the nr into AX
		PUSH DX 
		XOR DX, DX
		MOV DL, INNR[SI]		;it uses DX so that it adds into AX and not AL, thus carrying the value on addition from AL to AH
		ADD AX, DX
		POP DX
		
		INC SI
	LOOP NEXT

RET
CIT ENDP

;----------------------------------------- SORT PROCEDURE -----------------------------------------------

SORT PROC NEAR			; Sorts digits of AX decimal number in ascending order
				
	
	PUSH BX
	MOV BX, 10
	MOV CX, 4					
	MOV SI, 0
 	XOR DX, DX

	NEXTS:				;Puts nr from AX into AUX digit by digit by dividing with 10
		DIV BX
		MOV AUX[SI], DL
		XOR DX, DX
		INC SI
	LOOP NEXTS
	

	MOV CX, 3				
	MOV SI, 0

	NEXTI:			; Sorts the digits in AUX in ascending order using 2 loops. It compares first digit with every other one. When a smaller one is found they are switched
		PUSH CX		; It does the same for the second digit and the remaining ones after it and so on
					; Even though AUX is sorted in ascending order, the number placed in AX will have each digit in descending order, due to the way the last loop transfers
					; the number in AX

		MOV DI, SI		; the values on positions SI are compared to those on positions DI. On each iteration DI starts from SI+1
		INC DI
		NEXTJ:
			PUSH AX		; Places the digits that are to be compared into AX and DX
			PUSH DX
			XOR AX, AX
			XOR DX, DX
			MOV AL, AUX[SI]
			MOV DL, AUX[DI]
			
			CMP AX, DX		; if AX < DX nothing happens, else they switch places
			JB LESS
			
			MOV AUX[SI], DL
			MOV AUX[DI], AL
			
			LESS:
			INC DI
				
			POP AX
			POP DX
		LOOP NEXTJ
		
		INC SI			
		POP CX			;CX is used to count down for both loops, that's why is must be saved on the stack
	LOOP NEXTI

	
	
	MOV CX, 4
	MOV SI, 0

	NEXT3:				;The sorted digits are placed back into AX
		MUL BX			;Multiplies AX with 10 and adds each digit, thus reconstructing the nr into AX
		PUSH DX 
		XOR DX, DX
		MOV DL, AUX[SI]		;it uses DX so that it adds into AX and not AL, thus carrying the value on addition from AL to AH
		ADD AX, DX
		POP DX

		INC SI
	LOOP NEXT3

					
	POP BX
	
RET
SORT ENDP


;----------------------------------------- INVRS PROCEDURE -----------------------------------------------


INVRS PROC NEAR		;Takes the nr in AX and computes its inverse in BX
				;The result is the original nr in AX and its inverse in BX
		
	PUSH AX	
	XOR BX, BX

	MOV CX, 4
	NEXT2:			;AX is divided by 10, BX is multiplied with 10 and the rest from the division is added to BX, thus forming the nr in inverse order
		PUSH CX
		MOV CX, 10
		DIV CX
		
		XCHG AX, BX		;AX is used for multiplication, so BX and AX must be exchanged several times
		PUSH DX
		MUL CX
		POP DX
		XCHG BX, AX
		ADD BX, DX
		
		XOR DX, DX
		
		POP CX
	LOOP NEXT2
	POP AX

RET

INVRS ENDP

;----------------------------------------- ABSDIF PROCEDURE -----------------------------------------------

ABSDIF PROC NEAR
				; Does the absolute difference between AX and BX, stores it in DX, 
	CMP AX, BX		; Puts the bigger nr on AX, smaller on BX and theris absolute difference on DX
	JA AGREAT
	MOV DX, BX
	MOV BX, AX
	JMP SKIP

	AGREAT:
	MOV DX, AX

	SKIP:
	
	PUSH DX
	SUB DX, BX
	
	POP AX	
	

RET

ABSDIF ENDP

;----------------------------------------- SETTMP PROCEDURE -----------------------------------------------

SETTMP PROC NEAR				; A template was previously declared in the data segment, this function fills it so that it may be written to the output
						; puts AX into template at position BX and loads DX with the address of the template
	MOV CX, 4				
	MOV SI, BX
	MOV BX, 10
	XOR DX, DX
	NEXTT:				;Each digit is taken from AX, converted into ascii and placed in its proper place in the template
		DIV BX
		ADD DX, '0'
		MOV TEMPLT[SI], DL
		XOR DX, DX
		DEC SI
	LOOP NEXTT

	LEA DX, TEMPLT

RET

SETTMP ENDP

;----------------------------------------- WIF PROCEDURE -----------------------------------------------

WIF PROC NEAR	; Opens the file and places its handle on BX

    
    MOV AH, 3DH	; Opens the file
    MOV AL, 0
    OR AL, READ_WRITE
    MOV DX, ADR_FILE_NAME
    INT 21H
    MOV BX, AX ; Gets file handle

RET
WIF ENDP

;--------------------------------------------------------------------------------------------------------

CODE ENDS
END MAIN