# Mink Programming Language

## 1. Comments

Comments begin with #.

Example:

# This is a comment
Say "Hello"

---

## 2. Output

Say "Hello from Mink"

Say 123

---

## 3. Variables

Set name to "Mink"
Set score to 10

---

## 4. Arithmetic

Set score to 10

Add 5 to score
Subtract 2 from score
Multiply score by 3
Divide score by 2

---

## 5. Conditions

If score is greater than 10
    Say "High score"
End

If score equals 10
    Say "Exactly 10"
End

---

## 6. Else

If score is greater than 10
    Say "High"
Else
    Say "Low"
End

---

## 7. Loops

Repeat 5 times
    Say "Mink"
End

---

## 8. While

While score is less than 100
    Add 1 to score
End

---

## 9. Functions

Function greet(name)

    Say name

End

Call greet("Mink")

---

## 10. Return

Function add(a, b)

    Return a + b

End

Set result to Call add(5, 10)

---

## 11. Lists

Set numbers to [1, 2, 3, 4, 5]

Say numbers

---

## 12. Objects

Object player

    Set name to "Mink"
    Set health to 100

End

---

## 13. Modules

Import math
Import files
Import network

---

## 14. Events

On Start

    Say "Mink started"

End

---

## 15. UI

Window app

    Title "My App"
    Size 800 600

    Button start

        Text "Start"

    End

End

---

## 16. Games

Game "My Game"

    Scene Main

        Player player

    End

End
