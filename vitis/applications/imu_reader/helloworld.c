#include <stdio.h>
#include <xil_types.h>
#include "platform.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xil_cache.h"
#include "sleep.h"

#define BRAM_BASE    XPAR_AXI_BRAM_CTRL_0_BASEADDR   /* 0x40000000 */
#define BRAM_BYTES   0x2000                          /* 8 KB = 2048 words */
#define BRAM_WORDS   (BRAM_BYTES / 4)
#define FRAME_WORDS  1020                            

#define MYMEM_u(A) ((volatile u32 *)BRAM_BASE)[A]

#define SAMPLE_DELAY 10000   //In micro seconds

float translate_to_acc(u8 low, u8 high)
{
    int16_t raw = (s16)(((u16)high << 8) | (u16)low);
    float   ms2 = (float)raw / 8192.0f * 9.80665f;
    return ms2;
}

float gyro_to_degree_p_second(u8 low, u8 high)
{
    s16 raw = (s16)(((u16)high << 8) | (u16)low);
    return (float)raw * 0.00875f;
}

void print_float(const char *label, float val)
{
    int whole = (int)val;
    int frac  = (int)((val - (float)whole) * 1000.0f);
    if (frac < 0) frac = -frac;
    xil_printf("%s=%d.%03d  ", label, whole, frac);
}

void print_nr(float val){
    int whole = (int)val;
    int frac  = (int)((val - (float)whole) * 1000.0f);
    if (frac < 0) frac = -frac;
    xil_printf("%d.%03d", whole, frac);
}



int main()
{
    init_platform();

    Xil_DCacheDisable();   

    //xil_printf("BRAM test, base = 0x%x\r\n", (unsigned)BRAM_BASE);

    u32 addr_value = 0;

    while (1)
    {
       
        u32 ax_low_addr  = addr_value;
        u32 ax_high_addr = (addr_value + 1) % FRAME_WORDS;
        u8  ax_low  = (u8)(MYMEM_u(ax_low_addr)  & 0xFF);
        u8  ax_high = (u8)(MYMEM_u(ax_high_addr) & 0xFF);
 
        
        u32 ay_low_addr  = (addr_value + 2) % FRAME_WORDS;
        u32 ay_high_addr = (addr_value + 3) % FRAME_WORDS;
        u8  ay_low  = (u8)(MYMEM_u(ay_low_addr)  & 0xFF);
        u8  ay_high = (u8)(MYMEM_u(ay_high_addr) & 0xFF);
 
        
        u32 az_low_addr  = (addr_value + 4) % FRAME_WORDS;
        u32 az_high_addr = (addr_value + 5) % FRAME_WORDS;
        u8  az_low  = (u8)(MYMEM_u(az_low_addr)  & 0xFF);
        u8  az_high = (u8)(MYMEM_u(az_high_addr) & 0xFF);
 
              
        u32 gx_low_addr  = (addr_value + 6) % FRAME_WORDS;
        u32 gx_high_addr = (addr_value + 7) % FRAME_WORDS;
        u8  gx_low  = (u8)(MYMEM_u(gx_low_addr)  & 0xFF);
        u8  gx_high = (u8)(MYMEM_u(gx_high_addr) & 0xFF);
 
       
        u32 gy_low_addr  = (addr_value + 8) % FRAME_WORDS;
        u32 gy_high_addr = (addr_value + 9) % FRAME_WORDS;
        u8  gy_low  = (u8)(MYMEM_u(gy_low_addr)  & 0xFF);
        u8  gy_high = (u8)(MYMEM_u(gy_high_addr) & 0xFF);
 
        
        u32 gz_low_addr  = (addr_value + 10) % FRAME_WORDS;
        u32 gz_high_addr = (addr_value + 11) % FRAME_WORDS;
        u8  gz_low  = (u8)(MYMEM_u(gz_low_addr)  & 0xFF);
        u8  gz_high = (u8)(MYMEM_u(gz_high_addr) & 0xFF);
 
        float ax = translate_to_acc(ax_low, ax_high);
        float ay = translate_to_acc(ay_low, ay_high);
        float az = translate_to_acc(az_low, az_high);
        float gx = gyro_to_degree_p_second (gx_low, gx_high);
        float gy = gyro_to_degree_p_second (gy_low, gy_high);
        float gz = gyro_to_degree_p_second (gz_low, gz_high);
 
        print_nr(ax);   xil_printf(",");
        print_nr(ay);   xil_printf(",");
        print_nr(az);   xil_printf(",");
        print_nr(gx);   xil_printf(",");
        print_nr(gz);   xil_printf(",");
        print_nr(gy);
        xil_printf("\r\n");

        addr_value = (addr_value + 12) % FRAME_WORDS;
        usleep(SAMPLE_DELAY);

    }

    cleanup_platform();
    return 0;
}