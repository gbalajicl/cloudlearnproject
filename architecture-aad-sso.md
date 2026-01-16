```mermaid

graph TD;
    A[User] -->|Logs in| B(Azure AD);
    B -->|Grants token| C[Web App];
    C -->|Accesses API| D[API Service];
    D -->|Returns data| C;
    C -->|Displays data| A;
    A -->|Logs out| B;

```