
#include "defines.h"
#include "timer.h"
#include "lcd.h"
#include "keypad.h"
#include "pars.h"
#include "func.h" // Include func.h for math functions
#include <string.h>
#include <stdio.h>

#define MAX_EXPRESSION_LEN 60
#define LCD_COLS 20
#define INPUT_ROWS 3

static char expression_buffer[MAX_EXPRESSION_LEN + 1];
static int buffer_index = 0;
static int current_mode = 1;
static int showing_result = 0;

const char* keypad_mode_1[KEYPAD_ROWS][KEYPAD_COLS] = {
  {"0", "1", "2", "3", "4"},
  {"5", "6", "7", "8", "9"},
  {"+", "-", "*", "/", "sin("},
  {"cos(", "tan(", "exp(", "ln(", "3.14159"},
  {"Backspace", "Mode shift", "=", ".", "Clear"}
};

const char* keypad_mode_2[KEYPAD_ROWS][KEYPAD_COLS] = {
  {"8", "*", "/", "^", "fact("},
  {"ln(", "log10(", "3.14159", "8", "9"},
  {"(", ")", "^", "fact(", "asin("},
  {"acos(", "atan(", "mod(", "log10(", "3.14159"},
  {"Backspace", "Mode shift", "=", ".", "Clear"}
};

static void redraw() {
    lcd_clear();
    lcd_set_cursor(0, 0);
    int current_row = 0;
    for (int i = 0; i < buffer_index; ++i) {
        int row = i / LCD_COLS;
        if (row >= INPUT_ROWS) break; 
        
        if (row > current_row) {
            current_row = row;
            lcd_set_cursor(current_row, 0);
        }
        lcd_send_data(expression_buffer[i]);
    }
    int cursor_row = buffer_index / LCD_COLS;
    int cursor_col = buffer_index % LCD_COLS;
    if (cursor_row < INPUT_ROWS) {
        lcd_set_cursor(cursor_row, cursor_col);
    }
}

void handle_key_press(int key_index) {
    if (key_index < 0) return;

    int row = key_index / KEYPAD_COLS;
    int col = key_index % KEYPAD_COLS;
    const char* key_str = (current_mode == 1) ? keypad_mode_1[row][col] : keypad_mode_2[row][col];

    /*if (showing_result && strcmp(key_str, "=") != 0) {
        showing_result = 0;
        lcd_clear();
    }*/

    if (strcmp(key_str, "Clear") == 0) {
        buffer_index = 0;
        expression_buffer[0] = '\0';
        showing_result = 0;
        lcd_clear();
        lcd_print("Cleared");
        delay_ms(500);
        lcd_clear();
    } else if (strcmp(key_str, "Backspace") == 0) {
        if (buffer_index > 0) {
            // TODO: Does not handle multi-char tokens
            buffer_index--;
            expression_buffer[buffer_index] = '\0';
            redraw();
        }
    } else if (strcmp(key_str, "Mode shift") == 0) {
        current_mode = (current_mode == 1) ? 2 : 1;
        lcd_set_cursor(3, 0);
        lcd_print(current_mode == 1 ? "Mode 1              " : "Mode 2              ");
        delay_ms(500);
        lcd_set_cursor(3, 0);
        lcd_print("                    ");
        
        int cursor_row = buffer_index / LCD_COLS;
        int cursor_col = buffer_index % LCD_COLS;
        lcd_set_cursor(cursor_row, cursor_col);

    } else if (strcmp(key_str, "=") == 0) {
        if (buffer_index > 0) {
            char result[32];
            compute(expression_buffer, 0, 0, 0, result);
            
            char result_str[LCD_COLS + 1];
            snprintf(result_str, sizeof(result_str), "=%s", result);
            
            lcd_set_cursor(3, 0);
            lcd_print("                    "); 
            lcd_set_cursor(3, 0);
            lcd_print(result_str);
            
            buffer_index = 0;
            expression_buffer[0] = '\0';
            showing_result = 1;
        }
    } else {
        size_t key_len = strlen(key_str);
        if (buffer_index + key_len < MAX_EXPRESSION_LEN) {
            strcat(expression_buffer, key_str);
            buffer_index += key_len;
            redraw();
        } else {
            lcd_set_cursor(3, 0);
            lcd_print("Buffer Full!");
            delay_ms(1000);
            lcd_set_cursor(3, 0);
            lcd_print("                    ");
            
            int cursor_row = buffer_index / LCD_COLS;
            int cursor_col = buffer_index % LCD_COLS;
            lcd_set_cursor(cursor_row, cursor_col);
        }
    }
}

int main(void) {
    timer_init();
    delay_ms(1000);
    lcd_init();
    keypad_init();

    lcd_print("Calculator");
    delay_ms(1000);
    lcd_clear();

    while (1) {
        int key = keypad_scan();
        handle_key_press(key);
    }

    return 0;
}
