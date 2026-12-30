-- oink.industries
-- lua source: lua/zarev/vp/za0209/cmn_hit_medium__back.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[43] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[21] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[33] = r6
			else
				K[33] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[19] = r6
			else
				K[19] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[44] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[23] = r9
			else
				K[23] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[43] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[21] = r11
			end
			if (not r2) then
				K[44] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = (r2 * 2.0)
			r9 = fma(r7, 0.5, (-0.5))
			r7 = floor(r5)
			r5 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r6 = floor(r10)
			r10 = (r3 + 0)
			r13 = (r7 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r7 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = fma(r10, 4.4545455653805384, 0.25999999046325684)
			r15 = fma(r10, 4.4545455653805384, 0.25999999046325684)
			r16 = fma(r10, 4.4545455653805384, 0.25999999046325684)
			r10 = (r11 * 2.0)
			r17 = floor(r10)
			r10 = (r6 < 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r14)
			r14 = (r10 + r7)
			r10 = (r6 > 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.10999999940395355))
			r7 = fma(0, r10, 0.75)
			r19 = fma(0, r10, 0.75)
			r20 = fma(0, r10, 0.75)
			r10 = (0.0 - r18)
			r18 = (r10 + r6)
			r10 = (r3 + (-0.23000000417232513))
			r6 = (r3 + (-0.38999998569488525))
			r21 = (r17 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r17 > 0.0)
			r17 = (r21 and 1.0 or 0.0)
			r21 = fma((-3.0625004132744404), r10, 0.75)
			r23 = fma((-3.0625004132744404), r10, 0.75)
			r24 = fma((-3.0625004132744404), r10, 0.75)
			r10 = fma((-0.42622948256720522), r6, 0.25999999046325684)
			r25 = fma((-0.42622948256720522), r6, 0.25999999046325684)
			r26 = fma((-0.42622948256720522), r6, 0.25999999046325684)
			r6 = (r3 >= 0)
			r27 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r22)
			r22 = (r6 + r17)
			r6 = (r5 * 0)
			r5 = (r12 * 0)
			r12 = (r3 >= 0.10999999940395355)
			r17 = (r12 and 1.0 or 0.0)
			r12 = fma(r27, (-0.25999999046325684), 0.25999999046325684)
			r28 = fma(r27, (-0.25999999046325684), 0.25999999046325684)
			r29 = fma(r27, (-0.25999999046325684), 0.25999999046325684)
			r30 = fma(r6, 2.0, 0)
			r6 = (0.0 - r17)
			r31 = fma(r27, r6, r27)
			r27 = (r9 * 0)
			r9 = (r3 >= 0.23000000417232513)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r22 * 0)
			r22 = fma(r5, 2.0, 0)
			r5 = fma(r13, r31, r12)
			r12 = (0.0 - r6)
			r13 = fma(r17, r12, r17)
			r17 = fma(r15, r31, r28)
			r28 = fma(r16, r31, r29)
			r16 = (r14 * 0)
			r14 = (r3 >= 0.38999998569488525)
			r31 = (r14 and 1.0 or 0.0)
			r14 = fma(r27, 2.0, 0)
			r27 = fma(r7, r13, r5)
			r7 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r15 = fma(r19, r13, r17)
			r17 = (r18 * 0)
			r18 = (0.0 - r31)
			r19 = fma(r6, r18, r6)
			r6 = A.ScaleAttr[3]
			r18 = fma(r20, r13, r28)
			r20 = A.ScaleAttr[2]
			r28 = (r22 * r16)
			r13 = fma(r21, r19, r27)
			r21 = fma(r23, r19, r15)
			r15 = (r14 * r9)
			r23 = (r30 * r17)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r24, r19, r18)
			r18 = A.ScaleAttr[4]
			r24 = fma(r28, (-2.0), r22)
			r28 = fma(r15, (-2.0), r14)
			r14 = fma(r23, (-2.0), r30)
			r30 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r22 = (0.0 - r3)
			r19 = fma(r31, r22, r31)
			r31 = (r16 * r7)
			r16 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r32 = (r1 + D[2][4])
			r33 = (r9 * r5)
			r9 = (r17 * r29)
			r17 = fma(r31, (-2.0), r7)
			r31 = (r32 * r32)
			r7 = fma(r33, (-2.0), r5)
			r5 = fma(r10, r19, r13)
			r13 = fma(r25, r19, r21)
			r21 = fma(r9, (-2.0), r29)
			r9 = fma(r26, r19, r27)
			r19 = (r31 * 0)
			r31 = (r4 + (-0.5))
			r27 = (r2 + (-0.5))
			r26 = (r11 + (-0.5))
			r29 = (r19 * 0.5)
			r25 = (r29 * (-1))
			r29 = (r19 * 0.5)
			r10 = (r29 * 0)
			r29 = (r19 * 0.5)
			r19 = (r29 * 0)
			r29 = fma(r32, r30, r19)
			r19 = fma(r3, 0, r5)
			r5 = fma(r32, r23, r25)
			r23 = fma(r27, 6.2831854820251465, r7)
			r7 = fma(r31, 6.2831854820251465, r17)
			r31 = fma(r26, 6.2831854820251465, r21)
			r21 = fma(r29, r18, r16)
			r16 = (r8 * r19)
			r8 = fma(r3, 0, r13)
			r13 = fma(r32, r15, r10)
			r32 = fma(r5, r18, r22)
			r5 = fma(r3, 0, r9)
			r3 = fma(r14, r1, r31)
			K[42] = (r16 * D[3][2])
			r16 = (r21 * D[4][1])
			r31 = fma(r28, r1, r23)
			r23 = fma(r24, r1, r7)
			r7 = (r8 * r20)
			r8 = (r21 * D[6][1])
			r20 = fma(r13, r18, r12)
			r12 = (r21 * D[5][1])
			r21 = fma(r32, D[4][2], r16)
			r16 = (r5 * r6)
			K[13] = (r7 * D[3][3])
			r7 = cos(r3)
			r5 = fma(r32, D[5][2], r12)
			r12 = fma(r20, D[4][3], r21)
			K[14] = (r16 * D[3][4])
			r16 = fma(r32, D[6][2], r8)
			r8 = cos(r23)
			r32 = sin(r23)
			K[16] = sin(r3)
			r3 = cos(r31)
			r23 = fma(r20, D[5][3], r5)
			r5 = sin(r31)
			K[17] = (r12 + D[4][4])
			r12 = fma(r20, D[6][3], r16)
			K[18] = (r23 + D[5][4])
			r23 = (0.0 - W[17][1])
			r16 = (K[17] + r23)
			K[45] = (r7 * r8)
			K[24] = (r7 * r32)
			K[22] = (r12 + D[6][4])
			r12 = (r8 * r3)
			r23 = (r32 * r3)
			K[27] = (r7 * r3)
			r3 = (r8 * r5)
			r8 = (r32 * r5)
			K[29] = (r7 * r5)
			r5 = (0.0 - W[17][2])
			r7 = (K[18] + r5)
			r5 = (r16 * r16)
			r16 = (0.0 - r3)
			K[31] = fma(K[16], r23, r16)
			r16 = (0.0 - r23)
			K[37] = fma(K[16], r3, r16)
			K[38] = fma(K[16], r12, r8)
			K[35] = fma(K[16], r8, r12)
			r8 = fma(r7, r7, r5)
			K[39] = (0.0 - K[16])
			r5 = (0.0 - W[17][3])
			r7 = (K[22] + r5)
			r5 = fma(r7, r7, r8)
			r7 = sqrt(r5)
			K[15] = (r7 > 10)
			K[20] = r7
			r5 = mn(r7, 10)
			if K[15] then
				r8 = mx(r7, 100)
				K[20] = r8
			end
			K[25] = (r5 * 0.10000000000000001)
			K[26] = (0.0 - K[17])
			K[28] = (0.0 - K[18])
			K[34] = (0.0 - K[22])
			r5 = (r2 > 0.5)
			r8 = (r4 > 0.5)
			r7 = (r2 * 0)
			r12 = fma(r7, (-2.0), 0)
			r7 = fma(r2, 0, 1.75)
			r2 = (r4 * 0)
			r16 = fma(r4, 0, 1.75)
			r4 = fma(r2, (-2.0), 0)
			r2 = fma(r11, 6.2831854820251465, 6.2831854820251465)
			r11 = (0.0 - r4)
			r4 = fma(r1, 0, r11)
			r11 = fma(r1, 0, r12)
			r12 = (not r5)
			r5 = (true or r12)
			K[12] = (((r5 and tobit(-1) or 0)) ~= 0)
			K[9] = fma(r1, 0, r7)
			r7 = fma(r1, 0, r2)
			K[10] = fma(r1, 0, r16)
			r1 = (not r8)
			r8 = (true or r1)
			K[8] = (((r8 and tobit(-1) or 0)) ~= 0)
			r8 = fma(1, 0, r11)
			K[41] = fma(1, 0, r4)
			r4 = (0.0 - r7)
			K[36] = cos(r4)
			K[40] = sin(r4)
			K[32] = (0.0 - r8)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 0
		r5 = 0
		r6 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 0
			r5 = 0
			r6 = 1
		else
			r7 = K[11]
			r8 = px
			r9 = py
			r10 = pz
			r11 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = nx
			r12 = ny
			r13 = nz
			r14 = (K[42] * r11)
			r11 = (K[13] * r8)
			r8 = (K[14] * r10)
			r10 = (K[45] * r12)
			r15 = (0.0 - r12)
			r16 = (K[16] * r15)
			r15 = (r11 * K[39])
			r17 = (r11 * K[45])
			r18 = (K[24] * r12)
			r12 = fma(K[38], r9, r10)
			r10 = fma(K[27], r9, r16)
			r16 = fma(r14, K[27], r15)
			r15 = fma(r14, K[38], r17)
			r17 = fma(K[31], r9, r18)
			r18 = (r11 * K[24])
			r9 = fma(K[29], r8, r16)
			r16 = (0.0 * r11)
			r11 = fma(K[29], r13, r10)
			r10 = fma(K[37], r8, r15)
			r15 = fma(K[37], r13, r12)
			r12 = fma(r14, K[31], r18)
			r18 = (0.0 + r9)
			r9 = fma(0.0, r14, r16)
			r14 = (r11 * K[19])
			r16 = (0.0 + r10)
			r10 = fma(K[35], r13, r17)
			r13 = fma(K[35], r8, r12)
			r12 = (r18 * K[33])
			r17 = (r18 * K[19])
			r19 = fma(0.0, r8, r9)
			r8 = fma(r15, K[7], r14)
			r14 = (0.0 + r13)
			r13 = fma(r16, K[30], r12)
			r12 = fma(r16, K[7], r17)
			r17 = (r11 * K[33])
			r9 = (r19 + 1.0)
			r20 = r19
			if K[15] then
				r20 = 100
			end
			r19 = (r18 * K[43])
			r18 = r20
			if K[15] then
				r21 = (1.0 / r20)
				r18 = r21
			end
			r21 = fma(r14, K[44], r13)
			r13 = fma(r15, K[30], r17)
			r17 = (r11 * K[43])
			r11 = fma(r14, K[23], r12)
			r12 = fma(r10, K[23], r8)
			r8 = fma(K[17], r9, r21)
			r21 = fma(r16, K[11], r19)
			r16 = fma(r10, K[44], r13)
			r13 = fma(r15, K[11], r17)
			r15 = fma(K[18], r9, r11)
			r11 = (K[26] + r8)
			r8 = fma(r14, K[21], r21)
			if K[15] then
				r14 = (K[20] * r18)
				r7 = r14
			end
			r14 = fma(0.0, K[17], r16)
			r16 = (K[28] + r15)
			r15 = fma(r10, K[21], r13)
			r10 = fma(K[25], r11, K[17])
			r13 = fma(K[22], r9, r8)
			r9 = r10
			if K[15] then
				r10 = fma(r11, r7, K[17])
				r9 = r10
			end
			r10 = fma(0.0, K[18], r12)
			r12 = (r14 * W[2][1])
			r11 = fma(K[25], r16, K[18])
			r8 = (r14 * W[0][1])
			r18 = (K[34] + r13)
			r13 = r11
			if K[15] then
				r11 = fma(r16, r7, K[18])
				r13 = r11
			end
			r11 = (r9 * W[0][1])
			r16 = (r14 * W[1][1])
			r14 = fma(0.0, K[22], r15)
			r15 = fma(r10, W[2][2], r12)
			r12 = fma(K[25], r18, K[22])
			r21 = fma(r10, W[0][2], r8)
			r8 = (r9 * W[1][1])
			r17 = r12
			if K[15] then
				r12 = fma(r18, r7, K[22])
				r17 = r12
			end
			r12 = fma(r13, W[0][2], r11)
			r11 = fma(r10, W[1][2], r16)
			r16 = fma(r14, W[2][3], r15)
			r15 = fma(r14, W[0][3], r21)
			r21 = (r9 * W[2][1])
			r10 = fma(r13, W[1][2], r8)
			r8 = fma(r17, W[0][3], r12)
			r12 = fma(r14, W[1][3], r11)
			r11 = fma(0.0, W[0][4], r15)
			r15 = fma(r13, W[2][2], r21)
			r21 = fma(r17, W[1][3], r10)
			r10 = (r8 + W[0][4])
			r8 = fma(0.0, W[1][4], r12)
			r12 = (r11 * r11)
			r14 = fma(r17, W[2][3], r15)
			r15 = (r21 + W[1][4])
			r21 = (r10 * r10)
			r7 = fma(0.0, W[2][4], r16)
			r16 = fma(r8, r8, r12)
			r12 = (r14 + W[2][4])
			r14 = fma(r15, r15, r21)
			r21 = fma(r7, r7, r16)
			r16 = fma(r12, r12, r14)
			r14 = rsq(r21)
			r21 = rsq(r16)
			r16 = (r7 * r14)
			r7 = (r11 * r14)
			r11 = (r10 * r21)
			r18 = (r8 * r14)
			r8 = mx(r16, 0.20000000298023224)
			r16 = (r15 * r21)
			r14 = (r7 * r11)
			r19 = (r12 * r21)
			r21 = (r12 + 0.25)
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = fma(r18, r16, r14)
			r14 = fma(r19, r8, r12)
			r12 = (r7 * r14)
			r7 = (r18 * r14)
			r18 = (r8 * r14)
			r14 = fma(r12, (-2.0), r11)
			r11 = fma(r7, (-2.0), r16)
			r16 = fma(r18, (-2.0), r19)
			r19 = (0.0 + r14)
			r18 = (0.0 + r11)
			r7 = (r19 * r19)
			r19 = (r16 + 1.0)
			r16 = fma(r18, r18, r7)
			r18 = fma(r19, r19, r16)
			r19 = sqrt(r18)
			r18 = (r19 * 2.0)
			r19 = (1.0 / r18)
			r18 = (0.0 - r19)
			r16 = fma(r11, r18, 0.5)
			r11 = (r9 * W[3][1])
			r18 = (r10 * W[6][1])
			r7 = (r10 * W[7][1])
			r10 = fma(r13, W[3][2], r11)
			r11 = fma(r15, W[6][2], r18)
			r18 = fma(r15, W[7][2], r7)
			r15 = fma(r14, r19, 0.5)
			r14 = r16
			r19 = r15
			if (not K[12]) then
				r7 = (0.0 - r16)
				r16 = (r7 + 1.0)
				r14 = r16
			end
			r16 = fma(r17, W[3][3], r10)
			if (not K[8]) then
				r10 = (0.0 - r15)
				r15 = (r10 + 1.0)
				r19 = r15
			end
			r15 = fma(1, r14, (-0.5))
			r14 = fma(r21, W[6][3], r11)
			r11 = fma(r21, W[7][3], r18)
			r18 = (r16 + W[3][4])
			r16 = (r9 * W[11][1])
			r21 = (r9 * W[8][1])
			r10 = fma(1, r19, (-0.5))
			r19 = (r9 * W[9][1])
			r9 = (K[36] * r15)
			r7 = fma(r18, W[7][4], r11)
			r11 = fma(r13, W[11][2], r16)
			r16 = (1.0 / r7)
			r7 = fma(r13, W[8][2], r21)
			r21 = fma(r13, W[9][2], r19)
			r13 = (r15 * K[40])
			r15 = fma(K[40], r10, r9)
			r9 = fma(r18, W[6][4], r14)
			r14 = fma(r17, W[11][3], r11)
			r11 = fma(r17, W[8][3], r7)
			r7 = fma(r17, W[9][3], r21)
			r17 = (0.0 - r13)
			r13 = fma(K[36], r10, r17)
			r10 = fma(r15, K[9], K[32])
			r15 = fma(r13, K[10], K[41])
			r13 = (r9 * r16)
			r9 = (r14 + W[11][4])
			r14 = (r15 + 0.5)
			r15 = (r11 + W[8][4])
			r11 = (r7 + W[9][4])
			r7 = (r9 * r13)
			r13 = (r10 + 0.5)
			r4 = r15
			r5 = r11
			r1 = r7
			r6 = r9
			r2 = r14
			r3 = r13
		end
	end
	return r4, r5, r1, r6, r2, r3
end
return {pre = pre, vert = vert}

