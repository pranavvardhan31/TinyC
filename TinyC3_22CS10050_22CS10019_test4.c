// covering loops (while, do-while, for)

int main() {
    int x,y,z,i=0,j; 
    int arr[5];
    while (x > 0) {
        for(x = 10; x > 0; x--){
            x = 10;
        }
    }

    do 
	{
		--j;
		++i;
	}while(i<16);


    for (z = 0; z < 10; z++) {
        y = 30;
        y++;
    }

    return 0;
}