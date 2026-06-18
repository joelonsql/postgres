/* Processed by ecpg (regression mode) */
/* These include files are added by the preprocessor */
#include <ecpglib.h>
#include <ecpgerrno.h>
#include <sqlca.h>
/* End of automatic include section */
#define ECPGdebug(X,Y) ECPGdebug((X)+100,(Y))

#line 1 "key_join_arrow.pgc"
#include <stdio.h>


#line 1 "regression.h"






#line 3 "key_join_arrow.pgc"


int
main(void)
{
  /* exec sql begin declare section */
     
  
#line 9 "key_join_arrow.pgc"
 int id = 0 ;
/* exec sql end declare section */
#line 10 "key_join_arrow.pgc"


  { ECPGconnect(__LINE__, 0, "ecpg1_regression" , NULL, NULL , NULL, 0); }
#line 12 "key_join_arrow.pgc"

  { ECPGsetcommit(__LINE__, "on", NULL);}
#line 13 "key_join_arrow.pgc"


  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "create table ecpg_key_parent ( id int primary key )", ECPGt_EOIT, ECPGt_EORT);}
#line 15 "key_join_arrow.pgc"

  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "create table ecpg_key_child ( parent_id int not null references ecpg_key_parent ( id ) )", ECPGt_EOIT, ECPGt_EORT);}
#line 17 "key_join_arrow.pgc"

  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "insert into ecpg_key_parent values ( 42 )", ECPGt_EOIT, ECPGt_EORT);}
#line 18 "key_join_arrow.pgc"

  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "insert into ecpg_key_child values ( 42 )", ECPGt_EOIT, ECPGt_EORT);}
#line 19 "key_join_arrow.pgc"


  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "select p . id from ecpg_key_parent p join ecpg_key_child c for key p ( id ) <- c ( parent_id )", ECPGt_EOIT, 
	ECPGt_int,&(id),(long)1,(long)1,sizeof(int), 
	ECPGt_NO_INDICATOR, NULL , 0L, 0L, 0L, ECPGt_EORT);}
#line 23 "key_join_arrow.pgc"

  printf("key join result: sqlcode=%ld id=%d\n", sqlca.sqlcode, id);

  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "drop table ecpg_key_child", ECPGt_EOIT, ECPGt_EORT);}
#line 26 "key_join_arrow.pgc"

  { ECPGdo(__LINE__, 0, 1, NULL, 0, ECPGst_normal, "drop table ecpg_key_parent", ECPGt_EOIT, ECPGt_EORT);}
#line 27 "key_join_arrow.pgc"

  { ECPGdisconnect(__LINE__, "ALL");}
#line 28 "key_join_arrow.pgc"


  return 0;
}
