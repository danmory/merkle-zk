pragma circom 2.1.6;

include "circomlib/poseidon.circom";
include "circomlib/comparators.circom";

function log2(a) {
    if (a == 0) {
        return 0;
    }

    var r = 0;
    var n = 1;
   
    while (n < a) {
        r++;
        n *= 2;
    }

    return r;
}

template MerkleTree(N) {
    signal input root;
    signal input leaves[N];

    var d = log2(N);

    signal nodes[d][N/2];
    component hashing[d][N/2];

    for (var lvl = 0; lvl < d; lvl++) {
        var pairs = N >> (1 + lvl);
        for (var pair = 0; pair < pairs; pair++) {
            hashing[lvl][pair] = Poseidon(2);
            if (lvl == 0) {
                hashing[lvl][pair].inputs[0] <== leaves[pair * 2];
                hashing[lvl][pair].inputs[1] <== leaves[pair * 2 + 1];
            } else {
                hashing[lvl][pair].inputs[0] <== nodes[lvl-1][pair * 2];
                hashing[lvl][pair].inputs[1] <== nodes[lvl-1][pair * 2 + 1];
            }
            nodes[lvl][pair] <== hashing[lvl][pair].out;
        }
    }

    root === nodes[d-1][0];
}

template MerkleTreeUpdate (N) {
    signal input root;
    signal input leaves[N];
    signal input change_idx;
    signal input change_val;
    signal input new_root;

    component old_tree = MerkleTree(N);
    old_tree.root <== root;
    old_tree.leaves <== leaves;

    component is_valid_idx = IsZero();
    is_valid_idx.in <== change_idx - N;
    is_valid_idx.out === 0;

    signal new_leaves[N];
    component comp[N];
    signal is_equal[N];
    signal tmp[N];

    for (var i = 0; i < N; i++) {
        comp[i] = IsEqual();
        comp[i].in[0] <== i;
        comp[i].in[1] <== change_idx;
        is_equal[i] <== comp[i].out;

        tmp[i]    <== is_equal[i] * change_val;
        new_leaves[i] <== tmp[i] + (1 - is_equal[i]) * leaves[i];
    }

    component new_tree = MerkleTree(N);
    new_tree.root <== new_root;
    new_tree.leaves <== new_leaves;
}

component main { public [ root, change_idx, change_val, new_root ] } = MerkleTreeUpdate(4);

/* 
    INPUT = {
        "root" : "3330844108758711782672220159612173083623710937399719017074673646455206473965",
        "leaves" : ["1", "2", "3", "4"],
        "change_idx" : "0",
        "change_val" : "5",
        "new_root" : "18305924905970830439679845621793296378746416843370949505541382680363948258094"
    }
*/
