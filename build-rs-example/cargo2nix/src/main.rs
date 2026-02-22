
include!(concat!(env!("OUT_DIR"), "/foobar.rs"));

fn main() {
    println!("{}", cc());
    
}
