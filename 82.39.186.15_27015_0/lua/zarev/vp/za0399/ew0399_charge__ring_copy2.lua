-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_charge__ring_copy2.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r6)
			r9 = (r5 > 0.0)
			r5 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			if r9 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r7 = rsq(r6)
				r6 = r7
			else
				r6 = 0
			end
			r7 = r6
			if (not r10) then
				r7 = 0
			end
			K[25] = r7
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			if (not r9) then
				r5 = 0
			end
			K[12] = r5
			if r12 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			if r10 then
				r8 = (r7 * D[8][1])
				K[30] = r8
			else
				K[30] = 0
			end
			if r10 then
				r8 = (r7 * D[9][1])
				K[18] = r8
			else
				K[18] = 0
			end
			if r9 then
				r8 = (r5 * D[8][2])
				r13 = r8
			else
				r13 = 0
			end
			K[29] = r13
			if r9 then
				r13 = (r5 * D[9][2])
				r8 = r13
			else
				r8 = 0
			end
			r13 = (r11 + r2)
			K[24] = r8
			if r10 then
				r10 = (r7 * D[10][1])
				K[25] = r10
			end
			if r9 then
				r10 = (r5 * D[10][2])
				K[12] = r10
			end
			if (not r9) then
				K[24] = 0
			end
			if (not r9) then
				K[29] = 0
			end
			if (not r12) then
				r6 = 0
			end
			K[23] = r6
			if r12 then
				r9 = (r6 * D[8][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r12 then
				r9 = (r6 * D[9][3])
				K[7] = r9
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r6 * D[10][3])
				K[23] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[3]
			r6 = A.RandomAttr[2]
			r9 = (r4 * 2.0)
			r10 = floor(r9)
			r9 = (r12 * 2.0)
			r5 = floor(r9)
			r9 = (r6 * 2.0)
			r7 = floor(r9)
			r9 = (r10 < 0.0)
			r8 = (r9 and 1.0 or 0.0)
			r9 = (r10 > 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.20999999344348907))
			r11 = (r3 + (-0.10000000149011612))
			r2 = (r3 + (-0.37999999523162842))
			r14 = (0.0 - r8)
			r8 = (r14 + r10)
			r10 = (r3 + (-0.61000001430511475))
			r14 = (r5 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r3 + 0)
			r16 = (r5 > 0.0)
			r5 = (r16 and 1.0 or 0.0)
			r16 = fma(5.2033639509320988, r11, 0.88507002592086792)
			r17 = (r7 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(5.2033639509320988, r11, 0.88507002592086792)
			r19 = (r7 > 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = fma(5.2033639509320988, r11, 0.88507002592086792)
			r11 = fma(2.4754117256534971, r9, 1.4574400186538696)
			r20 = fma(2.4754117256534971, r9, 1.4574400186538696)
			r21 = fma(2.4754117256534971, r9, 1.4574400186538696)
			r9 = fma(1.0789999990830055, r10, 2.2580099105834961)
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r15)
			r15 = (r22 + r5)
			r5 = (r3 >= 0.10000000149011612)
			r22 = (r5 and 1.0 or 0.0)
			r5 = fma(1.6510863593485992, r2, 1.8782600164413452)
			r24 = fma(1.6510863593485992, r2, 1.8782600164413452)
			r25 = fma(r14, 5.8507000528171647, 0.30000001192092896)
			r26 = fma(r14, 5.8507000528171647, 0.30000001192092896)
			r27 = fma(r14, 5.8507000528171647, 0.30000001192092896)
			r14 = fma(1.6510863593485992, r2, 1.8782600164413452)
			r2 = fma(1.0789999990830055, r10, 2.2580099105834961)
			r28 = fma(1.0789999990830055, r10, 2.2580099105834961)
			r10 = (0.0 - r18)
			r18 = (r10 + r7)
			r7 = (r4 + r6)
			r10 = (r6 + r12)
			r29 = (r4 + r12)
			r30 = fma(r23, (-0.30000001192092896), 0.30000001192092896)
			r31 = fma(r23, (-0.30000001192092896), 0.30000001192092896)
			r32 = fma(r23, (-0.30000001192092896), 0.30000001192092896)
			r33 = (0.0 - r22)
			r34 = fma(r23, r33, r23)
			r33 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = fma(r29, 0.5, (-0.5))
			r29 = fma(r25, r34, r32)
			r25 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r35 = (r33 * 0)
			r33 = (r7 * 0)
			r7 = (r10 * 0)
			r10 = (r3 >= 0.20999999344348907)
			r36 = (r10 and 1.0 or 0.0)
			r10 = (r18 * 0)
			r18 = fma(r35, 2.0, 0)
			r35 = fma(r33, 2.0, 0)
			r33 = fma(r7, 2.0, 0)
			r7 = fma(r26, r34, r30)
			r30 = (r3 >= 0.37999999523162842)
			r26 = (r30 and 1.0 or 0.0)
			r30 = fma(r27, r34, r31)
			r34 = (0.0 - r36)
			r31 = fma(r22, r34, r22)
			r34 = (r8 * 0)
			r8 = (0.0 - r26)
			r22 = fma(r36, r8, r36)
			r36 = (r3 >= 0.61000001430511475)
			r8 = (r36 and 1.0 or 0.0)
			r36 = (r18 * r10)
			r27 = (r10 * r25)
			r10 = fma(r16, r31, r29)
			r29 = (r15 * 0)
			r15 = fma(r17, r31, r7)
			r17 = (0.0 - r8)
			r7 = fma(r26, r17, r26)
			r17 = fma(r19, r31, r30)
			r19 = fma(r27, (-2.0), r25)
			r25 = fma(r11, r22, r10)
			r11 = (r35 * r29)
			r10 = (r33 * r34)
			r27 = fma(r20, r22, r15)
			r15 = (r29 * r32)
			r29 = (r34 * r23)
			r34 = fma(r5, r7, r25)
			r5 = A.ScaleAttr[2]
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r21, r22, r17)
			r22 = fma(r11, (-2.0), r35)
			r11 = fma(r15, (-2.0), r32)
			r15 = fma(r29, (-2.0), r23)
			r23 = fma(r24, r7, r27)
			r27 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = (r6 + (-0.5))
			r6 = (0.0 - r3)
			r24 = fma(r8, r6, r8)
			r8 = fma(r14, r7, r25)
			r7 = fma(r36, (-2.0), r18)
			r18 = fma(r10, (-2.0), r33)
			r10 = fma(r27, 0, r19)
			r27 = fma(r4, 0, r15)
			r15 = A.ScaleAttr[3]
			r4 = fma(r12, 0, r11)
			r12 = fma(r28, r24, r23)
			r28 = fma(r2, r24, r34)
			r2 = A.ScaleAttr[4]
			r34 = fma(r9, r24, r8)
			r24 = fma(r7, r1, r10)
			r10 = (r1 + D[2][4])
			r7 = fma(r3, 2.6788198947906494, r12)
			r12 = fma(r18, r1, r27)
			r18 = fma(r22, r1, r4)
			r4 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r27 = fma(r3, 2.6788198947906494, r28)
			r28 = fma(r3, 2.6788198947906494, r34)
			r34 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r8 = (r10 * r10)
			r23 = (r7 * r5)
			r5 = (r13 * r27)
			r27 = sin(r12)
			r13 = cos(r12)
			r12 = (r8 * 0)
			r8 = cos(r24)
			r7 = sin(r24)
			K[27] = (r23 * D[3][3])
			r23 = cos(r18)
			r24 = sin(r18)
			r18 = (r28 * r15)
			r15 = (r12 * 0.5)
			r28 = (r15 * (-1))
			K[9] = (r5 * D[3][2])
			r5 = (r12 * 0.5)
			r15 = (r5 * 0)
			r5 = (r12 * 0.5)
			r12 = (r5 * 0)
			K[21] = (r18 * D[3][4])
			K[20] = (r13 * r23)
			K[19] = (0.0 - r27)
			r18 = (r8 * r23)
			r5 = (r7 * r24)
			K[22] = (r13 * r8)
			r11 = (r8 * r24)
			r8 = (r7 * r23)
			K[28] = fma(r27, r18, r5)
			K[26] = (r13 * r24)
			r24 = fma(r10, r4, r15)
			K[10] = (r13 * r7)
			r13 = (0.0 - r8)
			K[8] = fma(r27, r11, r13)
			r13 = fma(r10, r1, r28)
			r1 = fma(r24, r2, r34)
			r24 = (0.0 - r11)
			K[14] = fma(r27, r8, r24)
			r8 = fma(r10, r22, r12)
			r22 = fma(r13, r2, r3)
			K[16] = fma(r27, r5, r18)
			r18 = (r1 * D[4][1])
			r5 = (r1 * D[6][1])
			r27 = fma(r8, r2, r9)
			r9 = (r1 * D[5][1])
			r1 = fma(r22, D[4][2], r18)
			r18 = fma(r22, D[5][2], r9)
			r9 = fma(r27, D[4][3], r1)
			r1 = fma(r22, D[6][2], r5)
			r22 = fma(r27, D[5][3], r18)
			K[11] = (r9 + D[4][4])
			r9 = fma(r27, D[6][3], r1)
			K[15] = (r22 + D[5][4])
			K[17] = (r9 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, (-0.10000000149011612), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[27] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[19])
			r9 = (K[21] * r7)
			r7 = fma(r8, K[20], r6)
			r6 = (r5 * K[22])
			r10 = fma(r8, K[28], r6)
			r6 = fma(K[26], r9, r7)
			r7 = (r5 * K[10])
			r11 = fma(K[8], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[14], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[16], r9, r5)
			r5 = (r10 * K[18])
			r8 = fma(r7, K[29], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = (r10 * K[25])
			r10 = fma(r7, K[24], r5)
			r5 = fma(r9, K[13], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r7, K[12], r6)
			r7 = fma(r9, K[7], r10)
			r10 = fma(K[11], r8, r5)
			r5 = fma(r9, K[23], r11)
			r9 = fma(K[15], r8, r7)
			r7 = (r10 * W[0][1])
			r11 = (r10 * W[2][1])
			r6 = fma(K[17], r8, r5)
			r5 = (r10 * W[1][1])
			r8 = (r10 * W[9][1])
			r12 = fma(r9, W[0][2], r7)
			r7 = fma(r9, W[2][2], r11)
			r11 = fma(r9, W[1][2], r5)
			r5 = (r10 * W[3][1])
			r13 = fma(r9, W[9][2], r8)
			r8 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[2][3], r7)
			r7 = fma(r6, W[1][3], r11)
			r11 = fma(r9, W[3][2], r5)
			r5 = fma(r6, W[9][3], r13)
			r13 = (r8 + W[0][4])
			r8 = (r12 + W[2][4])
			r12 = (r7 + W[1][4])
			r7 = fma(r6, W[3][3], r11)
			r11 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r8 + 0)
			r8 = (r13 * W[6][1])
			r13 = (r7 + W[3][4])
			r7 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r8)
			r12 = (r10 * W[8][1])
			r8 = fma(r14, W[7][3], r7)
			r7 = (r10 * W[11][1])
			r10 = fma(r14, W[6][3], r5)
			r5 = fma(r9, W[8][2], r12)
			r12 = fma(r13, W[7][4], r8)
			r8 = fma(r9, W[11][2], r7)
			r9 = (1.0 / r12)
			r12 = fma(r13, W[6][4], r10)
			r10 = fma(r6, W[8][3], r5)
			r5 = fma(r6, W[11][3], r8)
			r8 = (r10 + W[8][4])
			r10 = (r5 + W[11][4])
			r5 = (r12 * r9)
			r12 = (r5 * r10)
			r2 = r8
			r3 = r11
			r1 = r12
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

