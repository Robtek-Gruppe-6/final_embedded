// Portable CPU reference and binary-vector checker for the HLS team.
#include "fpga_weights.h"
#include <cstdio>
#include <cstdint>
#include <cassert>
#include <cstdlib>

constexpr int A = ACTIVATION_SCALE;
int rounded(int64_t v, int d) {
    return int(v < 0 ? -((-v+d/2)/d) : (v+d/2)/d);
}

template<int T, int I, int O, int K, int P>
void block(const int (&x)[T][I], int (&out)[T/P][O],
           const int16_t (&w)[O][I][K], const int16_t (&b)[O],
           const int16_t (*skip)[I][1], const int16_t *sb) {
    for (int o=0;o<O;o++) {
        int mem=0, last=0, sum=0;
        for (int t=0;t<T;t++) {
            int32_t acc=b[o]*A;
            for (int i=0;i<I;i++)
                for (int k=0;k<K;k++) {
                    int j=t+k-K/2;
                    if (j>=0 && j<T) acc+=x[j][i]*w[o][i][k];
                }
            int32_t residual=0;
            if (skip) {
                residual=sb[o]*A;
                for (int i=0;i<I;i++) residual+=x[t][i]*skip[o][i][0];
            } else residual=x[t][o]*WEIGHT_SCALE;
            mem=rounded(mem*LIF_BETA_NUM,LIF_BETA_DEN)
                +rounded(acc+residual,WEIGHT_SCALE)-last;
            last=mem>LIF_THRESHOLD_Q ? A : 0;
            sum+=last;
            if ((t+1)%P==0) {
                out[t/P][o]=sum/P;
                sum=0;
            }
        }
    }
}

void predict(const int32_t raw[384][6], int32_t logits[5]) {
    int x[96][6]={}, a[48][24], b[24][32], c[24][32];
    for (int i=0;i<6;i++) {
        int64_t sum=0;
        for (int t=0;t<384;t++) sum+=raw[t][i];
        int offset=detrend_channel[i]?rounded(sum,384):0;
        for (int t=0;t<384;t++) {
            int v=rounded((int64_t(raw[t][i])-offset-normalization_mean_q[i])*A,
                          normalization_std_q[i]);
            assert(v>=-32768 && v<=32767);
            x[t/4][i]+=v;
        }
        for (int j=0;j<96;j++) x[j][i]=rounded(x[j][i],4);
    }
    block<96,6,24,7,2>(x,a,conv1_weights,conv1_bias,shortcut1_weights,shortcut1_bias);
    block<48,24,32,5,2>(a,b,conv2_weights,conv2_bias,shortcut2_weights,shortcut2_bias);
    block<24,32,32,3,1>(b,c,conv3_weights,conv3_bias,nullptr,nullptr);
    int features[224], f=0;
    for (int n:readout_levels)
        for (int i=0;i<32;i++)
            for (int j=0;j<n;j++) {
                int sum=0;
                for (int t=j*24/n;t<(j+1)*24/n;t++) sum+=c[t][i];
                features[f++]=rounded(sum,24/n);
            }
    for (int o=0;o<5;o++) {
        logits[o]=classifier_bias[o]*A;
        for (int i=0;i<224;i++) logits[o]+=features[i]*classifier_weights[o][i];
    }
}

int main() {
    FILE *inputs=fopen("test_raw_q16.bin","rb");
    FILE *expected=fopen("test_logits_fixed.bin","rb");
    if (!inputs || !expected) return 2;
    for (int n=0;n<713;n++) {
        int32_t raw[384][6], gold[5], actual[5];
        if (fread(raw,sizeof raw,1,inputs)!=1 || fread(gold,sizeof gold,1,expected)!=1) return 3;
        predict(raw,actual);
        for (int i=0;i<5;i++) if (actual[i]!=gold[i]) {
            printf("Mismatch window %d class %d: %d vs %d\n",n,i,actual[i],gold[i]);
            return 1;
        }
    }
    puts("PASS: all 3565 integer logits match across 713 windows");
}
