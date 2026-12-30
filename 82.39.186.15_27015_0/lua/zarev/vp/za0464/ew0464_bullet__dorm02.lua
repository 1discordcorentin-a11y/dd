-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__dorm02.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r3 + 0)
			r2 = (r3 + (-0.029999999329447746))
			r6 = (r3 + (-0.0099999997764825821))
			r7 = fma(r5, 47.999997019767697, 0.54000002145767212)
			r8 = fma(r5, 47.999997019767697, 0.54000002145767212)
			r9 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r12 = A.ScaleAttr[4]
			r13 = fma(r5, 47.999997019767697, 0.54000002145767212)
			r5 = fma(5.5000008381903367, r6, 1.0199999809265137)
			r14 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = (r1 + D[2][4])
			r1 = fma(5.5000008381903367, r6, 1.0199999809265137)
			r18 = fma(5.5000008381903367, r6, 1.0199999809265137)
			r6 = fma(r2, 3.500002374872397, 1.1299999952316284)
			r19 = fma(r2, 3.500002374872397, 1.1299999952316284)
			r20 = fma(r2, 3.500002374872397, 1.1299999952316284)
			r2 = (r17 * r17)
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0.0099999997764825821)
			r23 = (r21 and 1.0 or 0.0)
			r21 = (r2 * 0)
			r2 = (r3 >= 0.029999999329447746)
			r24 = (r2 and 1.0 or 0.0)
			r2 = fma(r22, (-0.54000002145767212), 0.54000002145767212)
			r25 = fma(r22, (-0.54000002145767212), 0.54000002145767212)
			r26 = fma(r22, (-0.54000002145767212), 0.54000002145767212)
			r27 = (0.0 - r23)
			r28 = fma(r22, r27, r22)
			r27 = (r21 * 0.5)
			r22 = (r27 * 0)
			r27 = (r21 * 0.5)
			r29 = (r27 * (-1))
			r27 = (r21 * 0.5)
			r21 = (r27 * 0)
			r27 = fma(r17, r9, r22)
			r9 = fma(r17, r10, r29)
			r29 = fma(r7, r28, r2)
			r7 = (0.0 - r24)
			r2 = fma(r23, r7, r23)
			r23 = fma(r8, r28, r25)
			r25 = (r3 >= 0.05000000074505806)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r27, r12, r14)
			r27 = fma(r17, r11, r21)
			r11 = fma(r9, r12, r15)
			r15 = fma(r5, r2, r29)
			r5 = A.ScaleAttr[2]
			r29 = (r25 * D[4][1])
			r9 = (0.0 - r3)
			r17 = fma(r24, r9, r24)
			r24 = fma(r27, r12, r16)
			r27 = (r25 * D[5][1])
			r16 = fma(r13, r28, r26)
			r28 = fma(r1, r2, r23)
			r23 = fma(r11, D[4][2], r29)
			r29 = fma(r6, r17, r15)
			r6 = A.ScaleAttr[3]
			r15 = (r25 * D[6][1])
			r25 = fma(r11, D[5][2], r27)
			r27 = fma(r18, r2, r16)
			r18 = fma(r19, r17, r28)
			r28 = fma(r24, D[4][3], r23)
			r23 = fma(r3, 1.2000000476837158, r29)
			r29 = fma(r11, D[6][2], r15)
			r15 = fma(r24, D[5][3], r25)
			r25 = fma(r20, r17, r27)
			r27 = fma(r3, 1.2000000476837158, r18)
			K[9] = (r28 + D[4][4])
			r28 = (r4 * r23)
			K[13] = (r15 + D[5][4])
			r15 = fma(r24, D[6][3], r29)
			r24 = fma(r3, 1.2000000476837158, r25)
			r25 = (K[9] * W[11][1])
			r3 = (K[9] * W[10][1])
			r29 = (r27 * r5)
			K[14] = (r28 * D[3][2])
			K[11] = (r15 + D[6][4])
			r15 = fma(K[13], W[11][2], r25)
			r25 = fma(K[13], W[10][2], r3)
			r3 = (r24 * r6)
			K[12] = (r29 * D[3][3])
			r29 = fma(K[11], W[11][3], r15)
			r15 = fma(K[11], W[10][3], r25)
			K[10] = (r3 * D[3][4])
			r3 = (r29 + W[11][4])
			r29 = (r15 + W[10][4])
			r15 = fma(0.0, r29, r3)
			r25 = (1.0 / r15)
			r15 = fma(0.0, r3, r29)
			r29 = (r15 * r25)
			r25 = (0.0 - W[18][2])
			r15 = fma(r29, W[18][4], r25)
			r25 = (1.0 / r15)
			r15 = (0.0 - W[18][3])
			r29 = fma(r25, r15, (-2))
			r15 = (r29 * 0.125)
			r29 = clamp(r15, 0.0, 1.0)
			K[8] = (r29 <= 0.0)
			if (not K[8]) then
			else
				K[7] = (W[18][2] * 5.0)
			end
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
			r6 = (K[14] * r8)
			r8 = (K[12] * r5)
			r5 = (r6 * W[12][1])
			r9 = (r6 * W[14][1])
			r10 = (K[10] * r7)
			r7 = (r6 * W[13][1])
			r6 = fma(r8, W[12][2], r5)
			r5 = fma(r8, W[14][2], r9)
			r9 = fma(r8, W[13][2], r7)
			r7 = fma(r10, W[12][3], r6)
			r6 = fma(r10, W[13][3], r9)
			r9 = (r7 + W[12][4])
			r7 = fma(r10, W[14][3], r5)
			r10 = (r9 + K[9])
			r9 = (r6 + W[13][4])
			r6 = (r7 + W[14][4])
			r7 = (r10 * W[10][1])
			r5 = (r9 + K[13])
			r9 = (r10 * W[9][1])
			r8 = (r10 * W[8][1])
			r11 = (r10 * W[11][1])
			r10 = (r6 + K[11])
			r6 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[9][2], r9)
			r9 = fma(r5, W[8][2], r8)
			r8 = fma(r5, W[11][2], r11)
			r11 = fma(r10, W[10][3], r6)
			r6 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[8][3], r9)
			r9 = fma(r10, W[11][3], r8)
			r8 = (r6 + W[9][4])
			r6 = (r7 + W[8][4])
			r7 = (r9 + W[11][4])
			r9 = (r11 + W[10][4])
			r2 = r6
			r4 = r8
			r1 = r9
			r3 = r7
			if (not K[8]) then
			else
				r1 = K[7]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

