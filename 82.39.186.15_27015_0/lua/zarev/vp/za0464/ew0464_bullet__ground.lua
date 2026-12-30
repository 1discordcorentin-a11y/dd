-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__ground.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r13 = r5
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[21] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r11) then
				r13 = 0
			end
			K[27] = r13
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[27] = r10
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[14] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[21] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[22] = r2
			if (not r12) then
				K[22] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[16] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[16] = r2
			end
			if (not r9) then
				K[10] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r2)
			r12 = fma(r13, 0.5, (-0.5))
			r13 = (r12 * 0)
			r12 = (r4 + r9)
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r9 + r2)
			r8 = fma(r12, 0.5, (-0.5))
			r12 = (r11 * 0)
			r11 = (r8 * 0)
			r8 = (r4 * 2.0)
			r5 = floor(r8)
			r8 = (r5 < 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.0099999997764825821))
			r6 = (r5 > 0.0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r7 = (0.0 - r10)
			r10 = (r7 + r5)
			r7 = (r9 * 2.0)
			r5 = fma(5.5000008381903367, r8, 1.0199999809265137)
			r15 = floor(r7)
			r7 = (r2 * 2.0)
			r16 = fma(r6, 47.999997019767697, 0.54000002145767212)
			r17 = floor(r7)
			r7 = (r3 + (-0.029999999329447746))
			r18 = fma(r6, 47.999997019767697, 0.54000002145767212)
			r19 = fma(5.5000008381903367, r8, 1.0199999809265137)
			r20 = fma(r6, 47.999997019767697, 0.54000002145767212)
			r6 = fma(5.5000008381903367, r8, 1.0199999809265137)
			r8 = fma(r7, 3.500002374872397, 1.1299999952316284)
			r21 = fma(r7, 3.500002374872397, 1.1299999952316284)
			r22 = fma(r7, 3.500002374872397, 1.1299999952316284)
			r7 = (r15 < 0.0)
			r23 = (r7 and 1.0 or 0.0)
			r7 = (r15 > 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = fma(r11, 2.0, 0)
			r11 = (r17 < 0.0)
			r24 = (r11 and 1.0 or 0.0)
			r11 = fma(r13, 2.0, 0)
			r13 = (r17 > 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r23)
			r23 = (r13 + r15)
			r15 = (0.0 - r24)
			r24 = (r15 + r17)
			r17 = fma(r12, 2.0, 0)
			r12 = (r3 >= 0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.0099999997764825821)
			r13 = (r12 and 1.0 or 0.0)
			r12 = fma(r15, (-0.54000002145767212), 0.54000002145767212)
			r25 = fma(r15, (-0.54000002145767212), 0.54000002145767212)
			r26 = fma(r15, (-0.54000002145767212), 0.54000002145767212)
			r27 = (0.0 - r13)
			r28 = fma(r15, r27, r15)
			r15 = fma(r18, r28, r12)
			r12 = fma(r16, r28, r25)
			r25 = fma(r20, r28, r26)
			r26 = (r3 >= 0.029999999329447746)
			r20 = (r26 and 1.0 or 0.0)
			r26 = (r23 * 0)
			r23 = (r24 * 0)
			r24 = (r10 * 0)
			r10 = (0.0 - r20)
			r28 = fma(r13, r10, r13)
			r13 = (r3 >= 0.05000000074505806)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r5, r28, r15)
			r15 = fma(r19, r28, r12)
			r19 = fma(r6, r28, r25)
			r25 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r12 = (0.0 - r3)
			r5 = fma(r20, r12, r20)
			r20 = A.ScaleAttr[2]
			r12 = fma(r8, r5, r13)
			r8 = fma(r21, r5, r15)
			r21 = (r17 * r26)
			r15 = (r26 * r25)
			r26 = (r23 * r6)
			r13 = (r24 * r28)
			r10 = fma(r21, (-2.0), r17)
			r17 = (r7 * r23)
			r23 = A.ScaleAttr[4]
			r21 = fma(r22, r5, r19)
			r5 = (r11 * r24)
			r24 = A.ScaleAttr[3]
			r19 = fma(r15, (-2.0), r25)
			r25 = fma(r26, (-2.0), r6)
			r6 = fma(r13, (-2.0), r28)
			r28 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r15 = (r1 + D[2][4])
			r22 = fma(r5, (-2.0), r11)
			r5 = fma(r17, (-2.0), r7)
			r17 = (r15 * r15)
			r7 = (r17 * 0)
			r17 = fma(r3, 1.2000000476837158, r12)
			r12 = fma(r3, 1.2000000476837158, r8)
			r8 = fma(r3, 1.2000000476837158, r21)
			r21 = (r7 * 0.5)
			r3 = (r21 * (-1))
			r21 = (r7 * 0.5)
			r11 = (r21 * 0)
			r21 = (r7 * 0.5)
			r7 = (r21 * 0)
			r21 = (r2 + (-0.5))
			r2 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r27 = (r9 + (-0.5))
			r9 = (r4 + (-0.5))
			r4 = fma(r15, r28, r7)
			r7 = fma(r21, 0, r6)
			r6 = fma(r27, 6.2831854820251465, r25)
			r27 = fma(r9, 0, r19)
			r19 = fma(r15, r13, r3)
			r3 = fma(r22, r1, r7)
			r7 = fma(r5, r1, r6)
			r5 = fma(r10, r1, r27)
			r27 = fma(r15, r26, r11)
			r11 = (r14 * r17)
			r14 = (r8 * r24)
			r8 = fma(r4, r23, r2)
			r4 = fma(r19, r23, r16)
			r19 = (r12 * r20)
			r12 = fma(r27, r23, r18)
			K[11] = (r11 * D[3][2])
			K[12] = (r19 * D[3][3])
			K[9] = (r14 * D[3][4])
			r14 = sin(r3)
			r19 = (r8 * D[6][1])
			r11 = cos(r3)
			r3 = sin(r7)
			r18 = (r8 * D[4][1])
			r27 = cos(r5)
			r23 = cos(r7)
			r7 = (r8 * D[5][1])
			K[30] = sin(r5)
			r5 = fma(r4, D[6][2], r19)
			r19 = (r14 * r3)
			r8 = (r11 * r3)
			K[28] = (r27 * r3)
			r3 = fma(r4, D[4][2], r18)
			r18 = fma(r4, D[5][2], r7)
			r7 = (r23 * r14)
			K[19] = (r27 * r14)
			r14 = (r11 * r23)
			K[17] = (r27 * r23)
			K[26] = (r27 * r11)
			r11 = fma(r12, D[6][3], r5)
			r5 = fma(r12, D[5][3], r18)
			r18 = fma(r12, D[4][3], r3)
			K[13] = fma(K[30], r14, r19)
			K[8] = fma(K[30], r19, r14)
			r19 = (0.0 - r7)
			K[29] = fma(K[30], r8, r19)
			r19 = (0.0 - r8)
			K[24] = fma(K[30], r7, r19)
			K[25] = (r5 + D[5][4])
			K[23] = (r18 + D[4][4])
			K[20] = (r11 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r8)
			r8 = (K[9] * r7)
			r7 = (K[12] * r5)
			r5 = (K[26] * r7)
			r9 = fma(K[19], r6, r5)
			r5 = (K[29] * r7)
			r10 = (K[13] * r7)
			r11 = (0.0 * r7)
			r7 = fma(K[8], r6, r5)
			r5 = fma(K[24], r6, r10)
			r10 = fma(0.0, r6, r11)
			r11 = (0.0 - r8)
			r6 = fma(K[30], r11, r9)
			r9 = fma(K[28], r8, r7)
			r7 = fma(0.0, r8, r10)
			r10 = fma(K[17], r8, r5)
			r8 = (0.0 + r9)
			r9 = (0.0 + r6)
			r6 = (r8 * K[21])
			r5 = (r8 * K[27])
			r11 = (r8 * K[18])
			r8 = fma(r9, K[22], r6)
			r6 = fma(r9, K[15], r5)
			r5 = fma(r9, K[14], r11)
			r9 = (0.0 + r10)
			r10 = fma(r9, K[10], r6)
			r6 = fma(r9, K[16], r8)
			r8 = fma(r9, K[7], r5)
			r9 = (r7 + 1.0)
			r7 = fma(K[23], r9, r10)
			r10 = fma(K[25], r9, r8)
			r8 = fma(K[20], r9, r6)
			r9 = (r7 * W[9][1])
			r6 = (r7 * W[11][1])
			r5 = (r7 * W[10][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r10, W[9][2], r9)
			r9 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[10][2], r5)
			r5 = fma(r10, W[8][2], r11)
			r10 = fma(r8, W[9][3], r7)
			r7 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r6)
			r6 = fma(r8, W[8][3], r5)
			r5 = (r10 + W[9][4])
			r10 = (r7 + W[11][4])
			r7 = (r9 + W[10][4])
			r9 = (r6 + W[8][4])
			r2 = r9
			r4 = r5
			r1 = r7
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

