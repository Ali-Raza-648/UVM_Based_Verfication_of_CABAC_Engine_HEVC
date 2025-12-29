The files are depedent very much so I compile and run the code on HM directory

---> path : HM/source/Lib/TLibCommon (please thoroughly understand c++ tb first)

---> files: (Made to run golden model)
            
            1 - ContextModel_tb.cpp

---> commands to run:
            
            1 - compile:

            g++ -FAST_BIT_EST ContextModel.cpp ContextModel_tb.cpp -o ctx_model (with FAST_BIT_EST)
            g++ ContextModel.cpp ContextModel_tb.cpp -o ctx_model (with FAST_BIT_EST)
            
            2 - run:

            ./ctx_model
            
            3- output:
            
            context_model_cpp_dump.csv (dump file used for comparison with python script)
