
include!(concat!(env!("OUT_DIR"), "/foobar.rs"));

fn main() {
    println!("11{}", cc());
    
}
