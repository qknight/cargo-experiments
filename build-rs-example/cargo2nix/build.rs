fn main() {
    let out_dir = std::env::var("OUT_DIR").unwrap();
    let dest_path = std::path::Path::new(&out_dir).join("foobar.rs");
    std::fs::write(dest_path, "fn cc() -> String {format!(\"h1i from foobar.rs\")}").unwrap();

    



    

}
