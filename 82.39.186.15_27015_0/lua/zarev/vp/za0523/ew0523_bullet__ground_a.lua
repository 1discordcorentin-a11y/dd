-- oink.industries
-- lua source: lua/zarev/vp/za0523/ew0523_bullet__ground_a.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 0)
			r5 = (r1 + 0)
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = (r4 * 0)
			r8 = (r4 * 0)
			r9 = mn(0.0, r4)
			r10 = fma(0.050000000000000003, r2, r6)
			r6 = fma(r5, 0.066666666666666666, r8)
			r5 = (D[8][1] * D[8][1])
			r8 = (r6 * 6.28318548)
			r2 = (D[10][1] * D[10][1])
			r11 = fma(D[8][2], D[8][2], r5)
			r5 = (r9 + (-0.0))
			r9 = clamp(r5, 0.0, 1.0)
			r5 = fma(D[8][3], D[8][3], r11)
			r11 = fma(D[10][2], D[10][2], r2)
			r2 = (r10 * 6.28318548)
			r12 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r5)
			r13 = floor(r10)
			r14 = fma(D[10][3], D[10][3], r11)
			r11 = floor(r6)
			r15 = sqrt(r12)
			r16 = cos(r2)
			r2 = (r7 > 0.0)
			r7 = sqrt(r14)
			r17 = (0.0 - r13)
			r13 = (r10 + r17)
			r10 = cos(r8)
			r8 = (0.0 - r11)
			r11 = (r6 + r8)
			r8 = A.ScaleAttr[1]
			r6 = (r15 > 0.0)
			r15 = fma(r13, 0, 1.0)
			r17 = r5
			r18 = r12
			r19 = r14
			if r2 then
				r20 = rsq(r5)
				r17 = r20
			end
			r20 = fma(r16, 0.5, 0.5)
			if r6 then
				r16 = rsq(r12)
				r18 = r16
			end
			r16 = (r7 > 0.0)
			r7 = fma(r10, 0.5, 0.5)
			r10 = (r13 >= 0.5)
			r13 = (r10 and 1.0 or 0.0)
			r10 = abs(r15)
			r15 = (r10 + (-0.0))
			r10 = (r11 >= 0.5)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(r20, 0, 1.0)
			if r16 then
				r20 = rsq(r14)
				r19 = r20
			end
			r20 = fma(r7, (-0.019999999552965164), 1.0)
			r7 = fma(r13, 0, 0)
			r13 = fma(r11, (-0.019999999552965164), 1.0)
			r11 = fma(r12, (-0.019999999552965164), 0.019999999552965164)
			r12 = (r9 + r8)
			r8 = (r10 * 1)
			r10 = (1 * r20)
			r20 = (0.0 - r7)
			r7 = (r20 + 1.0)
			r20 = abs(r13)
			r13 = (r20 + (-0.0))
			r20 = (0.0 - r11)
			r11 = (r20 + 1.0)
			r20 = r10
			r9 = r13
			if r6 then
				r14 = (r18 * D[8][2])
				r5 = r14
			else
				r5 = 0
			end
			r14 = fma(0, r15, r8)
			K[10] = r5
			if r6 then
				r5 = (r18 * D[9][2])
				r15 = r5
			else
				r15 = 0.019999999552965164
			end
			r5 = abs(r7)
			r7 = (r5 + (-0.0))
			r5 = fma(0, r13, r10)
			r13 = abs(r11)
			r11 = (r13 + (-0.0))
			K[26] = r15
			if r2 then
				r15 = (r17 * D[8][1])
				r13 = r15
			else
				r13 = 0
			end
			K[20] = r13
			if r2 then
				r13 = (r17 * D[9][1])
				r20 = r13
			end
			K[15] = r20
			if r2 then
				r20 = (r17 * D[10][1])
				r9 = r20
			end
			r20 = fma(0, r7, r14)
			K[11] = r9
			if r6 then
				r9 = (r18 * D[10][2])
				r18 = r9
			else
				r18 = 0
			end
			r9 = fma(0, r11, r5)
			K[25] = r18
			if r16 then
				r18 = (r19 * D[8][3])
				r5 = r18
			else
				r5 = 1
			end
			K[18] = r5
			if r16 then
				r5 = (r19 * D[9][3])
				r18 = r5
			else
				r18 = 0
			end
			K[14] = r18
			if r16 then
				r18 = (r19 * D[10][3])
				r19 = r18
			else
				r19 = 0
			end
			K[21] = r19
			if (not r2) then
				K[11] = 0
			end
			if (not r2) then
				K[15] = 0
			end
			if (not r2) then
				K[20] = 0
			end
			if (not r6) then
				K[25] = 0
			end
			if (not r6) then
				K[26] = 0
			end
			if (not r6) then
				K[10] = 0
			end
			if (not r16) then
				K[21] = 0
			end
			if (not r16) then
				K[14] = 0
			end
			if (not r16) then
				K[18] = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r2 = (r4 + r16)
			r19 = (r16 + r6)
			r18 = (r4 + r6)
			r5 = fma(r2, 0.5, (-0.5))
			r2 = fma(r19, 0.5, (-0.5))
			r19 = fma(r18, 0.5, (-0.5))
			r18 = (r3 + 0)
			r11 = (r4 * 2.0)
			r14 = floor(r11)
			r11 = (r16 * 2.0)
			r7 = floor(r11)
			r11 = (r6 * 2.0)
			r17 = fma(r18, 0, 1.3300000429153442)
			r13 = floor(r11)
			r11 = (r14 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = fma(r18, 30.000001862645192, 0.31000000238418579)
			r10 = (r14 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.0099999997764825821))
			r8 = fma(r18, 0, 1.3300000429153442)
			r18 = (r7 < 0.0)
			r21 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r15)
			r15 = (r18 + r14)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = fma(0, r10, 1.3300000429153442)
			r18 = fma(9.9999966472386568, r10, 0.61000001430511475)
			r22 = fma(0, r10, 1.3300000429153442)
			r10 = (r3 + (-0.019999999552965164))
			r23 = (r3 + (-0.039999999105930328))
			r24 = (r13 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r13 > 0.0)
			r13 = (r24 and 1.0 or 0.0)
			r24 = fma(r10, 0, 1.3300000429153442)
			r26 = fma(r10, 15.000000931322596, 0.70999997854232788)
			r27 = fma(r10, 0, 1.3300000429153442)
			r10 = (r15 * 1)
			r15 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r23, 0, 1.3300000429153442)
			r31 = fma(r23, 0, 1.0099999904632568)
			r32 = fma(r23, 0, 1.3300000429153442)
			r23 = (0.0 - r25)
			r25 = (r23 + r13)
			r23 = (r3 >= 0)
			r13 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.0099999997764825821)
			r33 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r21)
			r21 = (r23 + r7)
			r23 = fma(r13, (-1.3300000429153442), 1.3300000429153442)
			r7 = fma(r13, (-0.31000000238418579), 0.31000000238418579)
			r34 = fma(r13, (-1.3300000429153442), 1.3300000429153442)
			r35 = (r5 * 0)
			r5 = (r2 * 0)
			r2 = (r19 * 0)
			r19 = (0.0 - r33)
			r36 = fma(r13, r19, r13)
			r13 = (r21 * 0)
			r21 = (r3 >= 0.019999999552965164)
			r19 = (r21 and 1.0 or 0.0)
			r21 = fma(r35, 2.0, 0)
			r35 = fma(r5, 2.0, 0)
			r5 = fma(r2, 2.0, 0)
			r2 = fma(r11, r36, r7)
			r7 = fma(r8, r36, r34)
			r34 = (0.0 - r19)
			r8 = fma(r33, r34, r33)
			r33 = A.ScaleAttr[4]
			r34 = (r3 >= 0.039999999105930328)
			r11 = (r34 and 1.0 or 0.0)
			r34 = fma(r17, r36, r23)
			r17 = (r25 * 0)
			r25 = fma(r18, r8, r2)
			r2 = (r5 * r10)
			r18 = (r10 * r29)
			r10 = fma(r22, r8, r7)
			r7 = A.ScaleAttr[3]
			r22 = (0.0 - r11)
			r23 = fma(r19, r22, r19)
			r22 = fma(r14, r8, r34)
			r34 = A.ScaleAttr[2]
			r14 = fma(r18, (-2.0), r29)
			r29 = (r21 * r13)
			r18 = fma(r26, r23, r25)
			r26 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r8 = A.LocalVecAttr[3]
			r19 = fma(r24, r23, r22)
			r24 = fma(r27, r23, r10)
			r27 = fma(r29, (-2.0), r21)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r23 = (r1 + D[2][4])
			r22 = (r13 * r15)
			r13 = (r35 * r17)
			r36 = (r6 + (-0.5))
			r6 = (r17 * r28)
			r17 = (0.0 - r3)
			r37 = fma(r11, r17, r11)
			r17 = fma(r2, (-2.0), r5)
			r2 = fma(r22, (-2.0), r15)
			r22 = fma(r13, (-2.0), r35)
			r13 = fma(r36, 0, r14)
			r36 = fma(r30, r37, r19)
			r19 = fma(r31, r37, r18)
			r31 = fma(r32, r37, r24)
			r37 = fma(r6, (-2.0), r28)
			r6 = (r4 + (-0.5))
			r4 = (r16 + (-0.5))
			r16 = ((-3.3219280733895316) * r23)
			r28 = exp2(r16)
			r16 = fma((-0.43429447842558044), r28, 0.43429447842558044)
			r28 = (0.0 - r16)
			r16 = (r28 + r23)
			r28 = (r16 * 1.1111111129507607)
			r16 = (r28 * 0)
			r28 = (r16 * 0)
			r24 = (r16 * 0)
			r32 = (r16 * 0)
			r16 = ((-3.3219280733895316) * r23)
			r23 = exp2(r16)
			r16 = fma(r23, (-1.1111111129507607), 1.1111111129507607)
			r23 = fma(r4, 6.2831854820251465, r37)
			r4 = fma(r6, 0, r2)
			r2 = fma(r3, 1.0099999904632568, r19)
			r19 = fma(r16, r26, r28)
			r28 = fma(r17, r1, r13)
			r13 = fma(r3, 1.3300000429153442, r36)
			r36 = fma(r22, r1, r23)
			r22 = fma(r27, r1, r4)
			r27 = (r2 * r34)
			r34 = fma(r16, r25, r24)
			r24 = fma(r19, r33, r29)
			r19 = fma(r3, 1.3300000429153442, r31)
			r3 = (r12 * r13)
			r12 = (r9 * r27)
			r9 = cos(r28)
			r27 = sin(r28)
			r28 = fma(r34, r33, r21)
			r34 = sin(r22)
			r21 = cos(r22)
			r22 = fma(r16, r8, r32)
			r8 = (r24 * D[6][1])
			r16 = sin(r36)
			r32 = (r24 * D[4][1])
			r13 = cos(r36)
			r36 = (r24 * D[5][1])
			r24 = (r20 * r3)
			K[19] = (r12 * D[3][3])
			r12 = (r19 * r7)
			r19 = fma(r28, D[6][2], r8)
			r8 = fma(r28, D[4][2], r32)
			r32 = fma(r28, D[5][2], r36)
			K[22] = (r24 * D[3][2])
			K[24] = (r9 * r34)
			r24 = fma(r22, r33, r10)
			r33 = (r16 * r34)
			r10 = (r21 * r16)
			K[28] = (r9 * r16)
			r16 = (r13 * r34)
			K[30] = (r9 * r21)
			r34 = (r21 * r13)
			K[7] = (r12 * D[3][4])
			K[29] = (r9 * r13)
			K[8] = (0.0 - r27)
			r13 = (0.0 - r10)
			K[9] = fma(r27, r16, r13)
			r13 = (0.0 - r16)
			K[17] = fma(r27, r10, r13)
			r10 = fma(r24, D[6][3], r19)
			r19 = fma(r24, D[4][3], r8)
			K[12] = fma(r27, r34, r33)
			K[13] = fma(r27, r33, r34)
			r33 = fma(r24, D[5][3], r32)
			K[16] = (r19 + D[4][4])
			K[23] = (r33 + D[5][4])
			K[27] = (r10 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.20000000298023224, r6)
			r6 = (K[19] * r5)
			r5 = (K[22] * r8)
			r8 = (r6 * K[8])
			r9 = (K[7] * r7)
			r7 = (r6 * K[30])
			r10 = fma(r5, K[29], r8)
			r8 = (r6 * K[24])
			r11 = fma(r5, K[12], r7)
			r7 = fma(K[28], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[9], r8)
			r8 = fma(K[17], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(K[13], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[20])
			r5 = (r11 * K[15])
			r12 = fma(0.0, r9, r7)
			r7 = (r11 * K[11])
			r11 = (0.0 + r10)
			r10 = fma(r6, K[10], r8)
			r8 = fma(r6, K[26], r5)
			r5 = (r12 + 1.0)
			r12 = fma(r6, K[25], r7)
			r7 = fma(r11, K[18], r10)
			r10 = fma(r11, K[14], r8)
			r8 = fma(K[16], r5, r7)
			r7 = fma(r11, K[21], r12)
			r12 = fma(K[23], r5, r10)
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[11][1])
			r6 = (r8 * W[10][1])
			r9 = (r8 * W[8][1])
			r8 = fma(K[27], r5, r7)
			r7 = fma(r12, W[9][2], r10)
			r10 = fma(r12, W[11][2], r11)
			r11 = fma(r12, W[10][2], r6)
			r6 = fma(r12, W[8][2], r9)
			r12 = fma(r8, W[9][3], r7)
			r7 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[10][3], r11)
			r11 = fma(r8, W[8][3], r6)
			r8 = (r12 + W[9][4])
			r12 = (r7 + W[11][4])
			r7 = (r10 + W[10][4])
			r10 = (r11 + W[8][4])
			r3 = r10
			r4 = r8
			r1 = r7
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

