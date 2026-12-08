#include <iostream>
#include "snn_mlp.h"
#include "test_vectors.h"

int main() {
    int errors=0, correct=0, agreement=0;
    int confusion[NUM_CLASSES][NUM_CLASSES]={0};
    static data_t input[INPUT_SIZE];
    for (int n=0; n<TEST_COUNT; ++n) {
        for (int i=0; i<INPUT_SIZE; ++i) input[i]=test_inputs[n][i];
        uint8_t pred=255;
        acc_t logits[NUM_CLASSES]={0};
        snn_mlp(input,&pred,logits);
        bool pass=(pred==test_integer_predictions[n]);
        for (int k=0;k<NUM_CLASSES;++k) pass &= logits[k]==test_integer_logits[n][k];
        errors += !pass;
        correct += pred==test_labels[n];
        agreement += pred==test_float_predictions[n];
        if (pred<NUM_CLASSES) ++confusion[test_labels[n]][pred];
        std::cout << "row="<<test_row[n]<<" true="<<test_labels[n]<<" pred="<<int(pred)
                  <<" float="<<test_float_predictions[n]<<" integer reference="<<test_integer_predictions[n]
                  <<" "<<(pass?"PASS":"FAIL")<<" logits=";
        for(int k=0;k<NUM_CLASSES;++k) std::cout << double(logits[k])/SNN_MEM_SCALE<<" ";
        std::cout<<'\n';
    }
    std::cout<<"Accuracy: "<<100.0*correct/TEST_COUNT<<"%\nFloat agreement: "<<100.0*agreement/TEST_COUNT<<"%\n";
    std::cout<<"Confusion matrix (rows=true, cols=pred):\n";
    for(int i=0;i<NUM_CLASSES;++i){for(int j=0;j<NUM_CLASSES;++j)std::cout<<confusion[i][j]<<' ';std::cout<<'\n';}
    std::cout<<"Integer reference mismatches: "<<errors<<'\n';
    return errors ? 1 : 0;
}
