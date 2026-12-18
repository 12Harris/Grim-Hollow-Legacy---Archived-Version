class_name Config

## GLobal configuration settings

## Largest element that a set can contain
const SET_MAX_ELEMENT := 23
## Bits per array entry in a set (unsigned char = 8)
const SET_BITS_PER_ENTRY := 8
const SET_ARRAY_SIZE := SET_MAX_ELEMENT / SET_BITS_PER_ENTRY + 1   #3
