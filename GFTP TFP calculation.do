*****************************
//TITLE: DO FILE CALCULATE GTFP AND GTFP WITH ICT AND VISUALIZE
//AUTHOR: QUAN NGUYEN
//DATE CREATED: 01-07-2025
//DATE LAST REVISED: 16-08-2025
**I. Calculate GTFP 
*****************************
* 0) Load raw data
* 0) Load raw data (Sử dụng đúng đường dẫn của bạn)
import delimited "D:\NCKH\current\Bản nộp\OECD_input_output (4).csv", clear 
gen k1=k-ict
* 1) Create a STABLE country ID
capture drop countriesid
egen long countriesid = group(ref_area), label

* Crosswalk to map back ref_area later
preserve
keep ref_area countriesid
duplicates drop
tempfile xwalk
save `xwalk', replace
restore

* --- THIẾT LẬP THƯ MỤC KẾT QUẢ ---
* Lưu lại thư mục gốc
local original_dir "`c(pwd)'"
* Đường dẫn thư mục kết quả
local result_dir "D:\NCKH\current\Bản nộp"
* Tạo thư mục nếu chưa có
capture mkdir "`result_dir'"

* 2) Loop over sectors
levelsof econ_activity, local(sectors) // Loop by sectors
foreach s of local sectors {
    preserve
    
    * In ra để kiểm tra tiến độ
    di in yellow "------------------------------------"
    di in yellow "Dang chay sector: `s'"

    keep if econ_activity=="`s'"

    * Declare panel 
    xtset countriesid year

    * --- SỬA LỖI TÊN FILE TẠI ĐÂY ---
    * Dùng strtoname để biến tên ngành thành tên file an toàn (ví dụ: Agriculture)
    local safe_name = strtoname("`s'")
    
    * Định nghĩa 2 tên file riêng biệt:
    local file_dta "temp_`safe_name'.dta"  // File tạm để Stata tính toán
    local file_csv "MLPI_`safe_name'.csv"  // File kết quả cuối cùng

    * Di chuyển vào thư mục kết quả để tránh lỗi đường dẫn
    cd "`result_dir'"

    * Xóa file tạm cũ (nếu có) để tránh lỗi replace
    capture erase "`file_dta'"

    * CHẠY LỆNH (Chỉ lưu ra .dta)
    * Lưu ý: saving("`file_dta'") -> KHÔNG CÓ .csv, KHÔNG CÓ replace
    gtfpch k1 ict l ic = va : co2_emission, ///
        dmu(countriesid) global saving("`file_dta'")
    
    * ===============================================================

    * 3) Load lại file kết quả .dta
    capture noisily use "`file_dta'", clear
    
    if _rc != 0 {
        di in red "Loi: Khong tim thay ket qua cua nganh `s'"
        cd "`original_dir'"
        restore
        continue
    }

    * 4) Attach ref_area back
    capture confirm variable ref_area
    if _rc {
        merge m:1 countriesid using `xwalk', keep(match master) nogen
    }

    * 5) Clean columns
    capture drop Row
    capture rename Pdwise period
    capture rename TFPCH GML
    capture rename TECH EC_GML
    capture rename TECCH BPC_GML
    capture order ref_area period GML EC_GML BPC_GML

    * 6) Export ra file CSV (Lúc này mới dùng tên .csv)
    export delimited "`file_csv'", replace
    
    * Xóa file dta tạm cho nhẹ máy
    capture erase "`file_dta'"
    
    * Quay về thư mục gốc
    cd "`original_dir'"
    
    restore
}

di "XONG!"

**II. Calculate TFP
*****************************
* 0) Load raw data
import delimited "D:\NCKH\current\Bản nộp\OECD_input_output (4).csv", clear 

* --- [FIX 1] QUAN TRỌNG: CHUYỂN DỮ LIỆU SANG SỐ ---
* Bắt buộc phải có dòng này để tránh lỗi "Type mismatch"
destring k ict l ic va year, replace force ignore("," "..")

gen k1 = k - ict

* 1) Create a STABLE country ID
capture drop countriesid
egen long countriesid = group(ref_area), label

* Crosswalk to map back ref_area later
preserve
    keep ref_area countriesid
    duplicates drop
    tempfile xwalk
    save `xwalk', replace
restore

* --- THIẾT LẬP THƯ MỤC (CHỈ KHAI BÁO 1 LẦN) ---
local original_dir "`c(pwd)'"
* Chốt lưu vào folder result2 như code dưới của bạn
local result_dir "D:\NCKH\current\Bản nộp" 
capture mkdir "`result_dir'"

* 2) Loop over sectors
levelsof econ_activity, local(sectors)
foreach s of local sectors {
    preserve
    
    * In ra để kiểm tra tiến độ
    di in yellow "------------------------------------"
    di in yellow "Dang chay sector: `s'"

    keep if econ_activity=="`s'"

    * Declare panel 
    xtset countriesid year

    * --- SỬA LỖI TÊN FILE TẠI ĐÂY ---
    * Dùng strtoname để biến tên ngành thành tên file an toàn (ví dụ: Agriculture)
    local safe_name = strtoname("`s'")
    
    * Định nghĩa 2 tên file riêng biệt:
    local file_dta "temp_`safe_name'.dta"  // File tạm để Stata tính toán
    local file_csv "MPI_`safe_name'.csv"  // File kết quả cuối cùng

    * Di chuyển vào thư mục kết quả để tránh lỗi đường dẫn
    cd "`result_dir'"

    * Xóa file tạm cũ (nếu có) để tránh lỗi replace
    capture erase "`file_dta'"

    * CHẠY LỆNH (Chỉ lưu ra .dta)
    * Lưu ý: saving("`file_dta'") -> KHÔNG CÓ .csv, KHÔNG CÓ replace
		malmq2 k1 ict l ic = va , dmu(countriesid) global saving("`file_dta'")
    
    * ===============================================================

    * 3) Load lại file kết quả .dta
    capture noisily use "`file_dta'", clear
    
    if _rc != 0 {
        di in red "Loi: Khong tim thay ket qua cua nganh `s'"
        cd "`original_dir'"
        restore
        continue
    }

    * 4) Attach ref_area back
    capture confirm variable ref_area
    if _rc {
        merge m:1 countriesid using `xwalk', keep(match master) nogen
    }

    * 5) Clean columns
    capture drop Row
    capture rename Pdwise period
    capture rename TFPCH GM
    capture rename TECH EC_GM
    capture rename BPC BPC_GM
    capture order ref_area period GM EC_GM BPC_GM

    * 6) Export ra file CSV (Lúc này mới dùng tên .csv)
    export delimited "`file_csv'", replace
    
    * Xóa file dta tạm cho nhẹ máy
    capture erase "`file_dta'"
    
    * Quay về thư mục gốc
    cd "`original_dir'"
    
    restore
}


********************************************
// III. Merge GTFP results with and without ICT by sector
********************************************

* Tạo thư mục lưu kết quả hợp nhất nếu chưa có (chạy bên ngoài nếu cần)
* mkdir "D:\NCKH\current\merged_result"
local sectors "Manufacture Agriculture Services"
foreach s of local sectors {
    local tag = subinstr("`s'"," ","_",.)

    * Đọc kết quả GTFP
    import delimited "D:\NCKH\current\Bản nộp\MPI_`tag'.csv", varnames(1) clear

    tempfile withict
    save `withict'

    * Đọc kết quả TFP
    import delimited "D:\NCKH\current\Bản nộp\MLPI_`tag'.csv", varnames(1) clear

    * Ghép với kết quả có ICT
    merge 1:1 ref_area period using `withict', nogen
    * Xuất ra file kết quả đã ghép
    export delimited "D:\NCKH\current\Bản nộp\MLPI_`tag'_merged.csv", replace
}

