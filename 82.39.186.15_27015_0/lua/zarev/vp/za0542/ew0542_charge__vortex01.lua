-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_charge__vortex01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			K[17] = r12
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
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[20] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[18] = r6
			else
				K[18] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[19] = r6
			else
				K[19] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[34] = r6
			else
				K[34] = 0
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
			K[31] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[22] = r9
			else
				K[22] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[17] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[20] = r11
			end
			if (not r2) then
				K[31] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = (r4 * 2.0)
			r5 = floor(r11)
			r11 = A.RandomAttr[2]
			r7 = (r5 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.46000000834465027))
			r12 = (r5 > 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r10)
			r10 = (r12 + r5)
			r5 = (r2 * 2.0)
			r12 = (r11 * 2.0)
			r9 = floor(r5)
			r5 = (r3 + (-0.20999999344348907))
			r6 = floor(r12)
			r12 = fma(3.0730716675525764, r7, 0.5761299729347229)
			r13 = fma(3.0730716675525764, r7, 0.5761299729347229)
			r14 = fma(3.0730716675525764, r7, 0.5761299729347229)
			r7 = fma(1.2869197555232195, r5, 0.25440001487731934)
			r15 = fma(1.2869197555232195, r5, 0.25440001487731934)
			r16 = fma(1.2869197555232195, r5, 0.25440001487731934)
			r5 = (r3 + (-0.74000000953674316))
			r17 = (r9 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r3 + 0)
			r19 = (r6 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r6 > 0.0)
			r6 = (r19 and 1.0 or 0.0)
			r19 = fma((-0.38461540445420939), r5, 0.10000000149011612)
			r21 = (r9 > 0.0)
			r9 = (r21 and 1.0 or 0.0)
			r21 = fma((-0.38461540445420939), r5, 0.10000000149011612)
			r22 = fma((-0.38461540445420939), r5, 0.10000000149011612)
			r5 = fma(r17, 1.2114286800955463, 0)
			r23 = (0.0 - r20)
			r20 = (r23 + r6)
			r23 = fma(r17, 1.2114286800955463, 0)
			r6 = (0.0 - r18)
			r18 = (r6 + r9)
			r9 = fma(r17, 1.2114286800955463, 0)
			r17 = (r4 + r11)
			r6 = (r11 + r2)
			r24 = (r4 + r2)
			r25 = (r3 + (-0.60000002384185791))
			r26 = fma(r17, 0.5, (-0.5))
			r17 = (r3 >= 0)
			r27 = (r17 and 1.0 or 0.0)
			r17 = fma(r6, 0.5, (-0.5))
			r6 = fma(r24, 0.5, (-0.5))
			r24 = (r3 >= 0.20999999344348907)
			r28 = (r24 and 1.0 or 0.0)
			r24 = fma(0, r25, 1.0063600540161133)
			r29 = fma(0, r25, 1.0063600540161133)
			r30 = fma(0, r25, 1.0063600540161133)
			r25 = (r3 + (-0.64999997615814209))
			r31 = fma(r27, 0, 0)
			r32 = fma(r27, 0, 0)
			r33 = fma(r27, 0, 0)
			r34 = (r26 * 0)
			r26 = (r17 * 0)
			r17 = (0.0 - r28)
			r35 = fma(r27, r17, r27)
			r17 = (r6 * 0)
			r6 = fma((-10.07066351534819), r25, 1.0063600540161133)
			r27 = fma((-10.07066351534819), r25, 1.0063600540161133)
			r36 = fma((-10.07066351534819), r25, 1.0063600540161133)
			r25 = fma(r34, 2.0, 0)
			r34 = fma(r26, 2.0, 0)
			r26 = fma(r17, 2.0, 0)
			r17 = fma(r5, r35, r31)
			r5 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = fma(r23, r35, r32)
			r23 = (r3 >= 0.46000000834465027)
			r32 = (r23 and 1.0 or 0.0)
			r23 = (r20 * 0)
			r20 = (r3 >= 0.60000002384185791)
			r39 = (r20 and 1.0 or 0.0)
			r20 = fma(r9, r35, r33)
			r35 = (r18 * 0)
			r18 = (0.0 - r32)
			r33 = fma(r28, r18, r28)
			r28 = (r10 * 0)
			r10 = (r25 * r23)
			r18 = (r1 + D[2][4])
			r9 = fma(r7, r33, r17)
			r7 = (0.0 - r39)
			r17 = fma(r32, r7, r32)
			r32 = fma(r15, r33, r38)
			r15 = fma(r16, r33, r20)
			r16 = A.ScaleAttr[4]
			r20 = (r34 * r35)
			r33 = (r3 >= 0.64999997615814209)
			r38 = (r33 and 1.0 or 0.0)
			r33 = (r23 * r5)
			r23 = fma(r13, r17, r32)
			r32 = (r26 * r28)
			r13 = fma(r12, r17, r9)
			r9 = fma(r14, r17, r15)
			r17 = fma(r10, (-2.0), r25)
			r10 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r15 = fma(r20, (-2.0), r34)
			r20 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r7 = fma(r32, (-2.0), r26)
			r32 = (0.0 - r38)
			r26 = fma(r39, r32, r39)
			r32 = fma(r33, (-2.0), r5)
			r33 = (r35 * r31)
			r35 = (r18 * r18)
			r5 = (r28 * r37)
			r28 = fma(r24, r26, r13)
			r13 = fma(r29, r26, r23)
			r29 = fma(r33, (-2.0), r31)
			r33 = (r35 * 0)
			r35 = fma(r30, r26, r9)
			r30 = (r3 >= 0.74000000953674316)
			r9 = (r30 and 1.0 or 0.0)
			r30 = fma(r5, (-2.0), r37)
			r37 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r33 * 0.5)
			r5 = (r2 * (-1))
			r2 = (r33 * 0.5)
			r26 = (r2 * 0)
			r2 = (0.0 - r9)
			r31 = fma(r38, r2, r38)
			r38 = (r11 + (-0.5))
			r11 = (r33 * 0.5)
			r33 = (r11 * 0)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r37, 0, r32)
			r37 = fma(r4, 6.2831854820251465, r30)
			r4 = fma(r38, 0, r29)
			r38 = fma(r6, r31, r28)
			r28 = fma(r27, r31, r13)
			r27 = (0.0 - r3)
			r13 = fma(r9, r27, r9)
			r9 = fma(r36, r31, r35)
			r31 = fma(r18, r10, r33)
			r10 = A.ScaleAttr[2]
			r33 = fma(r18, r25, r5)
			r5 = A.ScaleAttr[3]
			r25 = fma(r17, r1, r11)
			r17 = fma(r7, r1, r37)
			r7 = fma(r15, r1, r4)
			r15 = fma(r19, r13, r38)
			r19 = fma(r21, r13, r28)
			r28 = fma(r22, r13, r9)
			r13 = fma(r31, r16, r20)
			r31 = fma(r18, r14, r26)
			r18 = fma(r33, r16, r34)
			r34 = fma(r3, 0, r15)
			r15 = cos(r25)
			r33 = fma(r3, 0, r19)
			r19 = sin(r25)
			r25 = cos(r17)
			r26 = fma(r3, 0, r28)
			r28 = sin(r17)
			r17 = (r13 * D[6][1])
			r3 = cos(r7)
			r14 = (r13 * D[4][1])
			K[23] = sin(r7)
			r7 = (r13 * D[5][1])
			r13 = (r8 * r34)
			r34 = fma(r31, r16, r12)
			r31 = (r33 * r10)
			r10 = fma(r18, D[6][2], r17)
			r17 = fma(r18, D[4][2], r14)
			r14 = fma(r18, D[5][2], r7)
			r18 = (r26 * r5)
			K[25] = (r13 * D[3][2])
			r13 = (r19 * r25)
			r5 = (r19 * r28)
			K[30] = (r19 * r3)
			r19 = (r28 * r15)
			r26 = (r25 * r15)
			K[33] = (r3 * r15)
			r15 = fma(r34, D[6][3], r10)
			r10 = fma(r34, D[4][3], r17)
			r17 = fma(r34, D[5][3], r14)
			K[32] = (r28 * r3)
			K[36] = (r25 * r3)
			K[29] = fma(K[23], r5, r26)
			r25 = (0.0 - r19)
			K[28] = fma(K[23], r13, r25)
			r25 = (0.0 - r13)
			K[39] = fma(K[23], r19, r25)
			K[40] = fma(K[23], r26, r5)
			K[9] = (r31 * D[3][3])
			K[8] = (r18 * D[3][4])
			K[11] = (r15 + D[6][4])
			K[10] = (r10 + D[4][4])
			K[13] = (r17 + D[5][4])
			r17 = (0.0 - K[10])
			r10 = (r17 + W[17][1])
			r17 = (0.0 - K[13])
			r15 = (r17 + W[17][2])
			r17 = (0.0 - K[11])
			r18 = (r17 + W[17][3])
			r17 = (r10 * r10)
			r31 = fma(r15, r15, r17)
			r17 = fma(r18, r18, r31)
			r31 = rsq(r17)
			r17 = (r10 * r31)
			r10 = (r15 * r31)
			r15 = (r18 * r31)
			K[15] = (r17 * 0.5)
			K[14] = (r10 * 0.5)
			K[16] = (r15 * 0.5)
			K[21] = (K[10] + K[15])
			K[27] = (K[13] + K[14])
			r15 = (0.0 - W[17][1])
			r10 = (K[21] + r15)
			r15 = (0.0 - W[17][2])
			r17 = (K[27] + r15)
			r15 = (r10 * r10)
			K[26] = (K[11] + K[16])
			r10 = fma(r17, r17, r15)
			r17 = (0.0 - W[17][3])
			r15 = (K[26] + r17)
			r17 = fma(r15, r15, r10)
			r15 = sqrt(r17)
			r17 = mn(r15, 1)
			K[41] = (r17 * 1)
			K[38] = (0.0 - K[21])
			K[37] = (0.0 - K[27])
			K[35] = (0.0 - K[26])
			K[24] = (0.0 - W[19][3])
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[8] * r7)
			r7 = (K[9] * r8)
			r8 = (K[25] * r6)
			r6 = (K[28] * r7)
			r9 = fma(K[36], r8, r6)
			r6 = (K[29] * r7)
			r10 = (K[30] * r7)
			r11 = (0.0 * r7)
			r7 = fma(K[40], r5, r9)
			r9 = fma(K[32], r8, r6)
			r6 = (0.0 - r8)
			r12 = fma(K[23], r6, r10)
			r6 = fma(0.0, r8, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[39], r5, r9)
			r9 = fma(K[33], r5, r12)
			r12 = fma(0.0, r5, r6)
			r6 = (r11 * K[17])
			r5 = (0.0 + r7)
			r7 = (r11 * K[18])
			r8 = (r11 * K[19])
			r11 = (0.0 + r9)
			r9 = (r12 + 1.0)
			r12 = fma(r5, K[34], r7)
			r7 = fma(r5, K[12], r6)
			r6 = fma(r5, K[7], r8)
			r5 = fma(r11, K[31], r12)
			r12 = fma(r11, K[20], r7)
			r7 = fma(r11, K[22], r6)
			r6 = fma(K[10], r9, r5)
			r5 = fma(K[13], r9, r7)
			r7 = fma(K[11], r9, r12)
			r9 = (r6 + K[15])
			r6 = (r5 + K[14])
			r5 = (r7 + K[16])
			r7 = (K[38] + r9)
			r9 = (K[37] + r6)
			r6 = (K[35] + r5)
			r5 = fma(K[41], r7, K[21])
			r7 = fma(K[41], r9, K[27])
			r9 = fma(K[41], r6, K[26])
			r6 = (r5 * W[10][1])
			r12 = (r5 * W[9][1])
			r11 = (r5 * W[11][1])
			r8 = (r5 * W[8][1])
			r5 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[8][2], r8)
			r8 = fma(r9, W[10][3], r5)
			r5 = fma(r9, W[9][3], r6)
			r6 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[8][3], r11)
			r11 = (r8 + W[10][4])
			r8 = (r5 + W[9][4])
			r5 = (r6 + W[11][4])
			r6 = (r12 + W[8][4])
			r12 = (r11 + K[24])
			r2 = r6
			r3 = r8
			r1 = r12
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

