#include "lcd.h"
#include "defines.h"
#include <avr/io.h>
#include <util/delay.h>

// --- Configuration ---
#define PCF8574_ADDR  0x27  // Change to 0x3F if 0x27 doesn't work
#define SOFT_I2C_DELAY_US 4 // Adjust speed (4us ~ 100kHz)

// --- Pin Definitions (Software I2C) ---
// Adjust these to match your soldered connections
#define I2C_PORT    PORTD
#define I2C_DDR     DDRD
#define I2C_PIN_REG PIND
#define SDA_PIN     PD3
#define SCL_PIN     PD2

// --- PCF8574 Pin Mapping ---
// P0=RS, P1=RW, P2=EN, P3=Backlight, P4-P7=Data
#define LCD_BL_FLAG   0x08
#define LCD_EN_FLAG   0x04
#define LCD_RW_FLAG   0x02
#define LCD_RS_FLAG   0x01

// --- Macros for Bit-Banging ---
// "Open Drain" emulation: 
// Low = Output Low
// High = Input (Float/Pullup)

#define SDA_LOW()   { I2C_DDR |= (1 << SDA_PIN); I2C_PORT &= ~(1 << SDA_PIN); }
#define SDA_HIGH()  { I2C_DDR &= ~(1 << SDA_PIN); I2C_PORT |= (1 << SDA_PIN); } // Enable internal pull-up
#define SDA_READ()  (I2C_PIN_REG & (1 << SDA_PIN))

#define SCL_LOW()   { I2C_DDR |= (1 << SCL_PIN); I2C_PORT &= ~(1 << SCL_PIN); }
#define SCL_HIGH()  { I2C_DDR &= ~(1 << SCL_PIN); I2C_PORT |= (1 << SCL_PIN); } // Enable internal pull-up



// --- Private Prototypes ---
static void soft_i2c_init(void);
static void soft_i2c_start(void);
static void soft_i2c_stop(void);
static uint8_t soft_i2c_write(uint8_t data);
static void lcd_send_i2c(uint8_t value, uint8_t mode);
static void lcd_write_nibble(uint8_t nibble, uint8_t mode);

// --- Public Functions ---

void lcd_init(void) {
    soft_i2c_init(); // Init bit-banged pins
    
    _delay_ms(50); // Power-up delay

    // Reset sequence (per HD44780 datasheet)
    // We send raw nibbles for the reset sequence
    lcd_write_nibble(0x30, 0); 
    _delay_ms(5);
    lcd_write_nibble(0x30, 0);
    _delay_us(150);
    lcd_write_nibble(0x30, 0);
    _delay_us(150);
    lcd_write_nibble(0x20, 0); // 4-bit mode
    _delay_us(150);

    // Standard Config
    lcd_send_command(0x28); // Function: 4-bit, 2-line
    lcd_send_command(0x0C); // Display ON, Cursor OFF
    lcd_clear();
    lcd_send_command(0x06); // Entry Increment
}

void lcd_send_command(uint8_t cmd) {
    uint8_t high = cmd & 0xF0;
    uint8_t low  = (cmd << 4) & 0xF0;
    lcd_write_nibble(high, 0);
    lcd_write_nibble(low, 0);
}

void lcd_send_data(uint8_t data) {
    uint8_t high = data & 0xF0;
    uint8_t low  = (data << 4) & 0xF0;
    lcd_write_nibble(high, LCD_RS_FLAG);
    lcd_write_nibble(low, LCD_RS_FLAG);
}

void lcd_print(const char *str) {
    while (*str) {
        lcd_send_data(*str++);
    }
}

void lcd_clear(void) {
    lcd_send_command(0x01);
    _delay_ms(2);
}

void lcd_set_cursor(uint8_t row, uint8_t col) {
    uint8_t address;
    switch (row) {
        case 0:
            address = 0x80 + col;
            break;
        case 1:
            address = 0xC0 + col;
            break;
        case 2:
            address = 0x94 + col;
            break;
        case 3:
            address = 0xD4 + col;
            break;
        default:
            address = 0x80 + col;
            break;
    }
    lcd_send_command(address);
}

// --- Internal LCD Helper Functions ---

static void lcd_write_nibble(uint8_t nibble, uint8_t mode) {
    uint8_t data_pack = nibble | mode | LCD_BL_FLAG;
    
    // Pulse Enable
    // 1. Enable High
    lcd_send_i2c(data_pack | LCD_EN_FLAG, mode);
    _delay_us(1); 
    
    // 2. Enable Low
    lcd_send_i2c(data_pack & ~LCD_EN_FLAG, mode);
    _delay_us(50);
}

static void lcd_send_i2c(uint8_t value, uint8_t mode) {
    soft_i2c_start();
    soft_i2c_write((PCF8574_ADDR << 1) | 0); // Address + Write
    soft_i2c_write(value);
    soft_i2c_stop();
}

// --- Software I2C (Bit-Banging) Implementation ---

static void soft_i2c_init(void) {
    SDA_HIGH();
    SCL_HIGH();
}

static void soft_i2c_start(void) {
    SDA_HIGH();
    SCL_HIGH();
    _delay_us(SOFT_I2C_DELAY_US);
    
    SDA_LOW(); // SDA goes low while SCL is high -> START
    _delay_us(SOFT_I2C_DELAY_US);
    
    SCL_LOW(); // Prepare for data
}

static void soft_i2c_stop(void) {
    SDA_LOW();
    _delay_us(SOFT_I2C_DELAY_US);
    
    SCL_HIGH();
    _delay_us(SOFT_I2C_DELAY_US);
    
    SDA_HIGH(); // SDA goes high while SCL is high -> STOP
    _delay_us(SOFT_I2C_DELAY_US);
}

static uint8_t soft_i2c_write(uint8_t data) {
    for (uint8_t i = 0; i < 8; i++) {
        // Prepare Data
        if (data & 0x80) {
            SDA_HIGH();
        } else {
            SDA_LOW();
        }
        data <<= 1;
        _delay_us(SOFT_I2C_DELAY_US);
        
        // Pulse Clock
        SCL_HIGH();
        _delay_us(SOFT_I2C_DELAY_US);
        SCL_LOW();
    }
    
    // ACK / NACK Clock Pulse
    // We release SDA to let slave drive it (ACK), but we ignore the value here
    SDA_HIGH(); 
    _delay_us(SOFT_I2C_DELAY_US);
    
    SCL_HIGH(); // Clock High (ACK happens here)
    _delay_us(SOFT_I2C_DELAY_US);
    
    // Optional: Read SDA_PIN_REG here if you needed to check ACK
    
    SCL_LOW();  // Clock Low
    
    return 0; // Return dummy success
}
