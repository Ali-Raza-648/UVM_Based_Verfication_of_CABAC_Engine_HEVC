import csv
import sys

def compare_csv(cpp_file, rtl_file):
    with open(cpp_file, newline='') as f_cpp, open(rtl_file, newline='') as f_rtl:
        cpp_reader = csv.reader(f_cpp)
        rtl_reader = csv.reader(f_rtl)

        cpp_header = next(cpp_reader)
        rtl_header = next(rtl_reader)

        # Header check
        if cpp_header != rtl_header:
            print("\n❌ HEADER MISMATCH")
            print("C++ Header:", cpp_header)
            print("RTL Header:", rtl_header)
            sys.exit(1)

        print("\n✅ Headers match\n")

        line_num = 2  # data line count (excluding header)

        for cpp_row, rtl_row in zip(cpp_reader, rtl_reader):
            if cpp_row != rtl_row:
                print("\n❌ MISMATCH FOUND")
                print(f"Line       : {line_num}")
                print("C++ Row    :", cpp_row)
                print("RTL Row    :", rtl_row)

                # Field-level mismatch
                for idx, (c_val, r_val) in enumerate(zip(cpp_row, rtl_row)):
                    if c_val != r_val:
                        print(f"  → Field '{cpp_header[idx]}' mismatch: "
                              f"C++={c_val} RTL={r_val}")

                return

            line_num += 1

        # Check for extra lines
        cpp_extra = list(cpp_reader)
        rtl_extra = list(rtl_reader)

        if cpp_extra or rtl_extra:
            print("\n❌ FILE LENGTH MISMATCH")
            print("Extra C++ rows:", cpp_extra)
            print("Extra RTL rows:", rtl_extra)
            return

        print("\n✅ SUCCESS: All rows match perfectly!\n")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python compare_context_model.py <cpp_dump.csv> <rtl_dump.csv>")
        sys.exit(1)

    compare_csv(sys.argv[1], sys.argv[2])