# Refactoring Global Variables in LibBinaryEncode

This document outlines the potential refactoring of the global variables `IsTrue` and `NumBool` in the LibBinaryEncode library.

## 1. Analysis of the Issues

The current implementation of LibBinaryEncode defines two global functions: `IsTrue` and `NumBool`. While this was likely done for convenience, it presents several issues:

*   **Global Namespace Pollution**: Global variables and functions in Lua are shared across all addons. This means that if another addon defines a function with the same name, it will overwrite the function from this library, or vice-versa. This can lead to unpredictable behavior and bugs that are very difficult to track down.
*   **Reduced Code Clarity**: When a function is called without a clear namespace (e.g., `IsTrue()` instead of `LBE:IsTrue()`), it can be difficult to determine where that function is defined. This makes the code harder to read and maintain.
*   **Potential for Bugs**: If another addon overwrites one of the global functions from this library, it can cause this library to behave in unexpected ways. For example, if another addon defines a function called `IsTrue` that has a different logic, it could cause this library to produce incorrect results.

## 2. Suggested Implementation

To address these issues, I recommend the following implementation:

1.  **Move the global functions into the `LBE` table**: The `IsTrue` and `NumBool` functions should be moved into the `LBE` table, so they are accessed as `LBE:IsTrue()` and `LBE:NumBool()`.
2.  **Update all internal calls**: All internal calls to these functions should be updated to use the new namespaced versions (e.g., `self:IsTrue()`).
3.  **Keep the global functions for backwards compatibility**: To avoid breaking existing addons that use the global functions, we can keep the global functions but mark them as deprecated.
4.  **Add a warning message to the deprecated functions**: We can add a warning message to the deprecated global functions that will be printed to the debug log when they are used. This will encourage developers to switch to the new namespaced versions.

Here is an example of how the deprecated `IsTrue` function would look:

```lua
function IsTrue(val,strict)
    LBE:LogWarning("The global function IsTrue() is deprecated and will be removed in a future version. Please use LBE:IsTrue() instead.")
    return LBE:IsTrue(val,strict)
end
```

## 3. Breaking API Changes

The suggested implementation is backwards-compatible, so it will not break any existing addons. However, it would be a good idea to eventually remove the global functions in a future major version of the library.

When the global functions are removed, it will be a **breaking API change**. This means that any addon that is still using the global functions will have to be updated to use the new namespaced versions.

By marking the global functions as deprecated and adding a warning message, we can give developers plenty of time to update their code before the global functions are removed.
