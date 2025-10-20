;Device Setup
;-------------------------------------------------------------------------------

; Configuration
; PIC16F883 Configuration Bit Settings

; Assembly source line config statements

; CONFIG1
  CONFIG  FOSC = XT	   
  CONFIG  WDTE = OFF            ; Watchdog Timer Enable bit (WDT disabled and can be enabled by SWDTEN bit of the WDTCON register)
  CONFIG  PWRTE = OFF           ; Power-up Timer Enable bit (PWRT disabled)
  CONFIG  MCLRE = ON            ; RE3/MCLR pin function select bit (RE3/MCLR pin function is MCLR)
  CONFIG  CP = OFF              ; Code Protection bit (Program memory code protection is disabled)
  CONFIG  CPD = OFF             ; Data Code Protection bit (Data memory code protection is disabled)
  CONFIG  BOREN = OFF           ; Brown Out Reset Selection bits (BOR disabled)
  CONFIG  IESO = OFF            ; Internal External Switchover bit (Internal/External Switchover mode is disabled)
  CONFIG  FCMEN = OFF           ; Fail-Safe Clock Monitor Enabled bit (Fail-Safe Clock Monitor is disabled)
  CONFIG  LVP = OFF             ; Low Voltage Programming Enable bit (RB3 pin has digital I/O, HV on MCLR must be used for programming)

; CONFIG2
  CONFIG  BOR4V = BOR40V        ; Brown-out Reset Selection bit (Brown-out Reset set to 4.0V)
  CONFIG  WRT = OFF             ; Flash Program Memory Self Write Enable bits (Write protection off)

// config statements should precede project file includes.
#include <xc.inc>
; Include Statements

; Code Section
;-------------------------------------------------------------------------------
    
; Register/Variable Setup
    SOMEVALUE EQU 0x5f				   
 ;Asign A Value To A Variable
 
; Start Of Program
    PSECT resetVect,class=CODE,delta=2	;Reset Vector Adress
    GOTO Start 

    PSECT isrVect,class=CODE,delta=2
    GOTO INTERRUPT_HANDLER
    
; Setup Code That Runs Once At Power Up/Reset
    PSECT code,class=CODE,delta=2
;------------------------------------------------------------------------   
Start:
   ;Bank 3
    BSF STATUS,5
    BSF STATUS,6
    MOVLW 0x00
    MOVWF TRISB
    MOVLW 0x80
    MOVWF OPTION_REG;Disables pull ups
    CLRF ANSELH
    CLRF ANSEL
    
    ;ANALOG SETUP
    MOVLW 0x01
    MOVWF ANSEL	    ;Enables Analog Inputs for AN0
    CLRF ANSELH
    ;------------
    
   ;BANK 2
    BCF STATUS,5
    CLRF CM2CON1
    
    ;ANALOG SETUP
    CLRF CM2CON0
    CLRF CM1CON0
    ;------------
    
   ;BANK 1
    BSF STATUS,5
    BCF STATUS,6
    CLRF IOCB
    CLRF PSTRCON
    CLRF ADCON1
    
    ;ANALOG SETUP
    MOVLW 0x00
    MOVWF WPUB	    ;Disables Pull ups
    MOVLW 0x01
    MOVWF TRISA
    MOVLW 0x00
    MOVWF TRISB
    MOVLW 0x00
    MOVWF TRISC	    ;Makes TRISA(B) Outputs

   ;BANK 0
    BCF STATUS,5
    CLRF PORTC
    CLRF RCSTA
    CLRF SSPCON
    CLRF T1CON
    CLRF CCP1CON
    CLRF CCP2CON
    CLRF PORTA
    CLRF PORTB
    CLRF PORTC
    
    ;ANALOG STUFF
    MOVLW 0x41
    MOVWF ADCON0    ;Sets Fosc/8, Analog channel to AN0, & Enables ADC

;-------------------------------------------------------
    ;Registers Associated with TIMER2
;INTCON - BIT(7&6)
    ;BIT 7 - GIE
	;1 = Enables all interrupts
	;0 = Disables all interrupts
    ;BIT 6 - PEIE
	;1 = Enables peripheral interrupts
	;0 = Disables peripheral interrupts

;PIR1 - BIT (1)
    ;BIT 1 - TMR2IF
	;1 = A TIMER2 to PR2 match occured(must be cleared in software)
	;0 = No TIMER2 to PR2 match
;PIE1 - BIT(1)
    ;BIT 1 - TMR2IE
	;1 = Enables the Timer2 to PR2 match interrupt
	;0 = Disables ""
;T2CON - BITS (6-0) PR2 - Timer2 Module Period Register
    ;BITS 6-3 - Timer2 Output Postscaler Select Bits
    ;BIT 2 - TIMER2 ON Bit
    ;BIT 1-0 - TIMER2 Clock Prescaler Select Bits
;---------------------------------------------------------
  
;Timer2	
    CLRF PIR1
    CLRF TMR2
    CLRF T2CON	  ;INIT ALL 0's on Startup
   
    BSF STATUS,5
    MOVLW 0x02
    MOVWF PIE1    ;Enable TMR2 INT Flag
    
    MOVLW 0xFF
    MOVWF PR2	  ;Sets TMR2 to compare to max count
   
    MOVLW 0xC0
    MOVWF INTCON
  
    BCF STATUS,5
    MOVLW 0x26
    MOVWF T2CON  ;Sets PreSclr.1:16 & PostSclr.1:5, Turns on TMR2
    

;----------------------General Purpose Registers----------------------
;General Purpose Registers
    W_SAVE   EQU    0x20    ;General Purpouse register for saving values during interrupt
    STATUS_SAVE EQU   0x21  ;General Purpouse register for saving values during interrupt
    WEIGHTED_BITS EQU 0x22  ;ADC Result From Bits Checked
    TIME EQU 0x23	    ;Stores PULSE WIDTH Delay Value
;----------------------------------------------------------------------   
MAIN:
    
    BSF ADCON0,0	;ADC ENABLE BIT
    BSF ADCON0,1	;A/D Conversion Bit
			;1 = A/D in progress
			;0 = A/D Not in progress
    MOVF ADRESH,0	;Takes ADC Value(BITS 0-7) -> W
    MOVWF PORTC
    
GOTO MAIN
;----------------------------------------------------------------------
INTERRUPT_HANDLER:
    ;Makes sure 20mS Pulse is active
    ;BANKSEL PORTB
    ;MOVLW 0x01
    ;XORWF PORTB,1
;----------------------
    MOVWF W_SAVE
    MOVF STATUS,0
    MOVWF STATUS_SAVE   ;Saving our location when interrupted
    BCF PIR1,1	    ;Clears TMR2 Interrupt flag
;----------------------
    
    BTFSC ADRESH,3	    ;Checks BIT3
    CALL BIT_3	    ;If ADRESH BIT 3 = 1
	
    BTFSC ADRESH,4	    ;Checks BIT4
    CALL BIT_4	    ;If ADRESH BIT 4  = 1	    
	
    BTFSC ADRESH,5	    ;Checks BIT5
    CALL BIT_5	    ;If ADRESH BIT 5 = 1
	
    BTFSC ADRESH,6	    ;Checks BIT6
    CALL BIT_6	    ;If ADRESH BIT 6 = 1
	
    BTFSC ADRESH,7	    ;Checks BIT7
    CALL BIT_7	    ;If ADRESH BIT 7 = 1
	
;By checking Bits 3-7, we can "weigh" the bit however we would like
;this means that we can assign it a specific value, and doing this allows
;us to forcefully change the resolution to whatever we need. So, instead
;of checking 256 different combinations, we can check 32 instead. Doing 
;this allows us to create a specific sequence with a unique number, from  
;the MSB's of the LED squence, which will correspond to a unique servo position
	
    MOVF WEIGHTED_BITS,0
    GOTO SERVO_POSITION
;----------------------CALLS----------------------
	  
BIT_3:
    MOVLW 0x01	    ;Weight of 1
    ADDWF WEIGHTED_BITS ;Adds 1 to WEIGHTED_BITS
RETURN
    
BIT_4:
    MOVLW 0x02	    ;Weight of 2
    ADDWF WEIGHTED_BITS ;Adds 2 to WEIGHTED_BITS
RETURN
    
BIT_5:
    MOVLW 0x04	    ;Weight of 4
    ADDWF WEIGHTED_BITS ;Adds 4 to WEIGHTED_BITS
RETURN
    
BIT_6:
    MOVLW 0x08	    ;Weight of 8
    ADDWF WEIGHTED_BITS ;Adds 8 to WEIGHTED_BITS
RETURN 
    
BIT_7:
    MOVLW 0x10	    ;Weight of 16
    ADDWF WEIGHTED_BITS ;Adds 16 to WEIGHTED_BITS
RETURN
    
;This checking of bits allows for a unique number to be generated from
;the LED's MSB. For example, if the squence checked was XXX01010, this
;would correspond to a decimal 10 in the WEIGHTED_BITS register.
    
;----------------------------------------------------------------------
    
;After the BIT_# has finished adding a value to WEIGHTED_BITS, we Go To
;SERVO_POSITION, where we will take the value from WEIGHTED_BITS and move
;a corresponding amount on the SERVO_POSITION lookup table. Since we have
;numbers 5 bits, that means we have 2^5 = 32 different positions.

SERVO_POSITION:
    ADDWF PCL,1		    ;ADD working resister to PC, starts look up table
	GOTO POS_1	    ;WEIGHTED_BIT value choosing a position
	GOTO POS_2
	GOTO POS_3
	GOTO POS_4
	GOTO POS_5
	GOTO POS_6
	GOTO POS_7
	GOTO POS_8
	GOTO POS_9
	GOTO POS_10
	GOTO POS_11
	GOTO POS_12
	GOTO POS_13
	GOTO POS_14
	GOTO POS_15
	GOTO POS_16
	GOTO POS_17
	GOTO POS_18
	GOTO POS_19
	GOTO POS_20
	GOTO POS_21
	GOTO POS_22
	GOTO POS_23
	GOTO POS_24
	GOTO POS_25
	GOTO POS_26
	GOTO POS_27
	GOTO POS_28
	GOTO POS_29
	GOTO POS_30
	GOTO POS_31
	GOTO POS_32
;----------------------------------------------------------------------
;After the lookup table goes to a specific position, we will load
;a specific HEX value into a "TIME" register and PORTB,0 is TOGGLED
;HIGH, this makes it so for X "TIME" PORTB will have a high signal
;which here will correspond to our PULSE WIDTH.
POS_1:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_2:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_3:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_4:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_5:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_6:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_7:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_8:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_9:
    MOVLW 0x40
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_10:
    MOVLW 0x48
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_11:
    MOVLW 0x50
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_12:
    MOVLW 0x58
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_13:
    MOVLW 0x60
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_14:
    MOVLW 0x68
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_15:
    MOVLW 0x70
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_16:
    MOVLW 0x78
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_17:
    MOVLW 0x80
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_18:
    MOVLW 0x88
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_19:
    MOVLW 0x90
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_20:
    MOVLW 0x98
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_21:
    MOVLW 0xA0
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_22:
    MOVLW 0xA8
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_23:
    MOVLW 0xB0
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_24:
    MOVLW 0xB8
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_25:
    MOVLW 0xC0
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_26:
    MOVLW 0xC8
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_27:
    MOVLW 0xD0
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_28:
    MOVLW 0xD8
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_29:
    MOVLW 0xE0
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_30:
    MOVLW 0xE8
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_31:
    MOVLW 0xF0
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY
POS_32:
    MOVLW 0xF8
    MOVWF TIME
    BSF PORTB,0
    GOTO PW_DELAY 
;----------------------------------------------------------------------
;The delay is how far the servo moves, by keeping it on for X amount
;of "TIME". By changing the amount of "TIME" in INLINE delay, the servo
;also moves by some amount of degrees.
PW_DELAY:
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP			    ;PAD FOR CORRECT DELAY TIME
    DECFSZ TIME		    ;Decrements time until 0
    GOTO PW_DELAY
    GOTO INTERRUPT_END	    ;ENDS INTERRUPT
;----------------------------------------------------------------------  
;When the PW_DELAY ends, which does a standard interrupt restore routine
;and resets some registers to clear them up for use when another interrupt
;occurs.
INTERRUPT_END:
    BCF PORTB,0		    ;Turns off servo for rest of 20ms period
    MOVLW 0x00
    MOVWF WEIGHTED_BITS	    ;Clears register for a new sequence
    
    MOVF STATUS_SAVE,0	    ;Moves F -> W
    MOVWF STATUS	    ;Restores Status
    MOVF W_SAVE,0		    ;Restores W
RETFIE
;----------------------------------------------------------------------    
END 