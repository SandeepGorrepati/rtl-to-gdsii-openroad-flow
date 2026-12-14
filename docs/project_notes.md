# Implementation notes

The original [generic synthesis checks](../proof/UPGRADE_VALIDATION.md) remain in CI. The [local Sky130 HD implementation](../physical/README.md) adds a separate routed layout, extracted timing, DRC and adapted LVS checks. Generic cell counts and the physical reports describe different stages. The physical scripts leave the original ALU RTL unchanged.
