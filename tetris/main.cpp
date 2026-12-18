#include <iostream>

class Tetris
{

    private:
        static constexpr int COLS = 10;
        static constexpr int ROWS = 20;
        int board[ROWS][COLS] = {0};
        

        struct Tetromino 
        {
            int grid[4][4];
            int colorId;
            
        };

        Tetromino pieces[7];

    public:



};


int main()
{

}