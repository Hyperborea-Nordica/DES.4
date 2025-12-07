/*
 * DES File Encryption/Decryption Utility
 * Based on Bruce Schneier's "Applied Cryptography" DES implementation
 * Windows CLI utility for file encryption/decryption
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifdef _WIN32
#include <io.h>
#include <fcntl.h>
#define READ_BINARY "rb"
#define WRITE_BINARY "wb"
#else
#define READ_BINARY "r"
#define WRITE_BINARY "w"
#endif

typedef unsigned long word32;
typedef unsigned char byte;

typedef struct keysched {
    struct keystage {
        word32 h, l;
    } KS[16];
} keysched;

/* External DES functions from fastdes.c */
extern void fsetkey(byte key[8], keysched *ks);
extern void fencrypt(byte block[8], int decrypt, keysched *ks);

/* Modes of operation */
#define MODE_ECB 0
#define MODE_CBC 1

void print_usage(const char *progname) {
    printf("\n");
    printf("DES File Encryption/Decryption Utility\n");
    printf("Based on Bruce Schneier's Applied Cryptography\n");
    printf("========================================\n\n");
    printf("Usage: %s [options] <input_file> <output_file>\n\n", progname);
    printf("Options:\n");
    printf("  -e              Encrypt mode (default)\n");
    printf("  -d              Decrypt mode\n");
    printf("  -k <key>        Hex key (16 hex digits, 8 bytes)\n");
    printf("  -p <password>   Use password (will be hashed to key)\n");
    printf("  -m <mode>       Mode: ecb or cbc (default: cbc)\n");
    printf("  -v              Verbose output\n");
    printf("  -h              Show this help\n\n");
    printf("Examples:\n");
    printf("  Encrypt with password:\n");
    printf("    %s -e -p mypassword input.txt encrypted.bin\n\n", progname);
    printf("  Decrypt with password:\n");
    printf("    %s -d -p mypassword encrypted.bin decrypted.txt\n\n", progname);
    printf("  Encrypt with hex key (ECB mode):\n");
    printf("    %s -e -k 0123456789ABCDEF -m ecb data.bin output.bin\n\n", progname);
    printf("Note: DES uses 56-bit keys (8 bytes with parity bits)\n");
    printf("      CBC mode is more secure than ECB for most applications\n\n");
}

/* Convert hex string to bytes */
int hex_to_bytes(const char *hex, byte *bytes, int max_len) {
    int len = strlen(hex);
    if (len > max_len * 2) len = max_len * 2;
    
    for (int i = 0; i < len / 2; i++) {
        char tmp[3] = {hex[i*2], hex[i*2+1], 0};
        bytes[i] = (byte)strtol(tmp, NULL, 16);
    }
    return len / 2;
}

/* Print bytes as hex */
void print_hex(const char *label, const byte *data, int len) {
    printf("%s: ", label);
    for (int i = 0; i < len; i++) {
        printf("%02x", data[i]);
        if (i == 3) printf(".");
    }
    printf("\n");
}

/* Simple password-to-key derivation (for demonstration) */
void password_to_key(const char *password, byte key[8]) {
    int len = strlen(password);
    memset(key, 0, 8);
    
    /* Simple hash: XOR password bytes into key with rotation */
    for (int i = 0; i < len; i++) {
        key[i % 8] ^= password[i];
        key[(i + 1) % 8] ^= (password[i] << 1) | (password[i] >> 7);
    }
    
    /* Mix the key a bit more */
    for (int i = 0; i < 8; i++) {
        key[i] ^= key[(i + 3) % 8];
    }
}

/* Generate random IV for CBC mode */
void generate_iv(byte iv[8]) {
    srand((unsigned int)time(NULL));
    for (int i = 0; i < 8; i++) {
        iv[i] = rand() & 0xFF;
    }
}

/* XOR two 8-byte blocks */
void xor_blocks(byte *dest, const byte *src) {
    for (int i = 0; i < 8; i++) {
        dest[i] ^= src[i];
    }
}

/* Encrypt file using DES */
int encrypt_file(const char *infile, const char *outfile, 
                 byte key[8], int mode, int verbose) {
    FILE *fin, *fout;
    keysched ks;
    byte block[8], prev_block[8], iv[8];
    size_t bytes_read, total_bytes = 0;
    int padding = 0;
    
    /* Open files */
    fin = fopen(infile, READ_BINARY);
    if (!fin) {
        fprintf(stderr, "Error: Cannot open input file '%s'\n", infile);
        return 1;
    }
    
    fout = fopen(outfile, WRITE_BINARY);
    if (!fout) {
        fprintf(stderr, "Error: Cannot create output file '%s'\n", outfile);
        fclose(fin);
        return 1;
    }
    
    /* Set up key schedule */
    fsetkey(key, &ks);
    
    if (verbose) {
        print_hex("Key", key, 8);
        printf("Mode: %s\n", mode == MODE_CBC ? "CBC" : "ECB");
        printf("Encrypting...\n");
    }
    
    /* For CBC mode, generate and write IV */
    if (mode == MODE_CBC) {
        generate_iv(iv);
        fwrite(iv, 1, 8, fout);
        memcpy(prev_block, iv, 8);
        if (verbose) print_hex("IV", iv, 8);
    }
    
    /* Process file block by block */
    while ((bytes_read = fread(block, 1, 8, fin)) > 0) {
        /* Apply padding for last block */
        if (bytes_read < 8) {
            padding = 8 - bytes_read;
            for (int i = bytes_read; i < 8; i++) {
                block[i] = padding;
            }
        } else {
            padding = 0;
        }
        
        /* CBC mode: XOR with previous ciphertext */
        if (mode == MODE_CBC) {
            xor_blocks(block, prev_block);
        }
        
        /* Encrypt block */
        fencrypt(block, 0, &ks);
        
        /* Save for next CBC iteration */
        if (mode == MODE_CBC) {
            memcpy(prev_block, block, 8);
        }
        
        fwrite(block, 1, 8, fout);
        total_bytes += bytes_read;
        
        if (bytes_read < 8) break;
    }
    
    /* If file size is multiple of 8, add full padding block */
    if (padding == 0) {
        memset(block, 8, 8);
        if (mode == MODE_CBC) {
            xor_blocks(block, prev_block);
        }
        fencrypt(block, 0, &ks);
        fwrite(block, 1, 8, fout);
    }
    
    fclose(fin);
    fclose(fout);
    
    if (verbose) {
        printf("Encrypted %lu bytes\n", (unsigned long)total_bytes);
        printf("Output written to '%s'\n", outfile);
    }
    
    return 0;
}

/* Decrypt file using DES */
int decrypt_file(const char *infile, const char *outfile, 
                 byte key[8], int mode, int verbose) {
    FILE *fin, *fout;
    keysched ks;
    byte block[8], prev_block[8], iv[8], temp[8];
    size_t total_bytes = 0;
    int is_last_block = 0;
    
    /* Open files */
    fin = fopen(infile, READ_BINARY);
    if (!fin) {
        fprintf(stderr, "Error: Cannot open input file '%s'\n", infile);
        return 1;
    }
    
    fout = fopen(outfile, WRITE_BINARY);
    if (!fout) {
        fprintf(stderr, "Error: Cannot create output file '%s'\n", outfile);
        fclose(fin);
        return 1;
    }
    
    /* Set up key schedule */
    fsetkey(key, &ks);
    
    if (verbose) {
        print_hex("Key", key, 8);
        printf("Mode: %s\n", mode == MODE_CBC ? "CBC" : "ECB");
        printf("Decrypting...\n");
    }
    
    /* For CBC mode, read IV */
    if (mode == MODE_CBC) {
        if (fread(iv, 1, 8, fin) != 8) {
            fprintf(stderr, "Error: Cannot read IV from encrypted file\n");
            fclose(fin);
            fclose(fout);
            return 1;
        }
        memcpy(prev_block, iv, 8);
        if (verbose) print_hex("IV", iv, 8);
    }
    
    /* Read all blocks, but delay writing to handle padding */
    byte next_block[8];
    int has_next = (fread(next_block, 1, 8, fin) == 8);
    
    while (has_next) {
        memcpy(block, next_block, 8);
        has_next = (fread(next_block, 1, 8, fin) == 8);
        is_last_block = !has_next;
        
        /* Save ciphertext for CBC */
        if (mode == MODE_CBC) {
            memcpy(temp, block, 8);
        }
        
        /* Decrypt block */
        fencrypt(block, 1, &ks);
        
        /* CBC mode: XOR with previous ciphertext */
        if (mode == MODE_CBC) {
            xor_blocks(block, prev_block);
            memcpy(prev_block, temp, 8);
        }
        
        /* Handle last block padding */
        if (is_last_block) {
            int padding = block[7];
            if (padding > 0 && padding <= 8) {
                /* Verify padding */
                int valid = 1;
                for (int i = 8 - padding; i < 8; i++) {
                    if (block[i] != padding) {
                        valid = 0;
                        break;
                    }
                }
                if (valid) {
                    fwrite(block, 1, 8 - padding, fout);
                    total_bytes += 8 - padding;
                } else {
                    /* Invalid padding, write full block */
                    fwrite(block, 1, 8, fout);
                    total_bytes += 8;
                }
            } else {
                fwrite(block, 1, 8, fout);
                total_bytes += 8;
            }
        } else {
            fwrite(block, 1, 8, fout);
            total_bytes += 8;
        }
    }
    
    fclose(fin);
    fclose(fout);
    
    if (verbose) {
        printf("Decrypted %lu bytes\n", (unsigned long)total_bytes);
        printf("Output written to '%s'\n", outfile);
    }
    
    return 0;
}

int main(int argc, char *argv[]) {
    int encrypt_mode = 1;
    int mode = MODE_CBC;
    int verbose = 0;
    byte key[8] = {0};
    int key_set = 0;
    char *infile = NULL, *outfile = NULL;
    
    /* Parse command line arguments */
    for (int i = 1; i < argc; i++) {
        if (argv[i][0] == '-') {
            switch (argv[i][1]) {
                case 'e':
                    encrypt_mode = 1;
                    break;
                case 'd':
                    encrypt_mode = 0;
                    break;
                case 'k':
                    if (i + 1 < argc) {
                        i++;
                        if (hex_to_bytes(argv[i], key, 8) < 8) {
                            fprintf(stderr, "Warning: Key is shorter than 8 bytes, padding with zeros\n");
                        }
                        key_set = 1;
                    } else {
                        fprintf(stderr, "Error: -k requires hex key argument\n");
                        return 1;
                    }
                    break;
                case 'p':
                    if (i + 1 < argc) {
                        i++;
                        password_to_key(argv[i], key);
                        key_set = 1;
                    } else {
                        fprintf(stderr, "Error: -p requires password argument\n");
                        return 1;
                    }
                    break;
                case 'm':
                    if (i + 1 < argc) {
                        i++;
                        if (strcmp(argv[i], "ecb") == 0) {
                            mode = MODE_ECB;
                        } else if (strcmp(argv[i], "cbc") == 0) {
                            mode = MODE_CBC;
                        } else {
                            fprintf(stderr, "Error: Unknown mode '%s'. Use 'ecb' or 'cbc'\n", argv[i]);
                            return 1;
                        }
                    } else {
                        fprintf(stderr, "Error: -m requires mode argument\n");
                        return 1;
                    }
                    break;
                case 'v':
                    verbose = 1;
                    break;
                case 'h':
                    print_usage(argv[0]);
                    return 0;
                default:
                    fprintf(stderr, "Error: Unknown option '%s'\n", argv[i]);
                    print_usage(argv[0]);
                    return 1;
            }
        } else {
            /* Non-option argument - input or output file */
            if (infile == NULL) {
                infile = argv[i];
            } else if (outfile == NULL) {
                outfile = argv[i];
            } else {
                fprintf(stderr, "Error: Too many file arguments\n");
                print_usage(argv[0]);
                return 1;
            }
        }
    }
    
    /* Validate arguments */
    if (infile == NULL || outfile == NULL) {
        fprintf(stderr, "Error: Input and output files required\n");
        print_usage(argv[0]);
        return 1;
    }
    
    if (!key_set) {
        fprintf(stderr, "Error: Key or password required (use -k or -p)\n");
        print_usage(argv[0]);
        return 1;
    }
    
    /* Execute encryption or decryption */
    if (verbose) {
        printf("\n=== DES %s ===\n", encrypt_mode ? "Encryption" : "Decryption");
        printf("Input:  %s\n", infile);
        printf("Output: %s\n", outfile);
    }
    
    int result;
    if (encrypt_mode) {
        result = encrypt_file(infile, outfile, key, mode, verbose);
    } else {
        result = decrypt_file(infile, outfile, key, mode, verbose);
    }
    
    if (result == 0 && verbose) {
        printf("\nOperation completed successfully!\n");
    }
    
    /* Clear sensitive data */
    memset(key, 0, sizeof(key));
    
    return result;
}

