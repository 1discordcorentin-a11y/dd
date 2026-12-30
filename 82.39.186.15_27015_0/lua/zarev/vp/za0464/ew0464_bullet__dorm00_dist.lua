-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__dorm00_dist.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r5 = A.ScaleAttr[3]
			r2 = (r3 >= 0.0099999997764825821)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = A.ScaleAttr[2]
			r8 = (r3 + 0)
			r9 = fma(r8, 47.999997019767697, 0.54000002145767212)
			r10 = fma(r8, 47.999997019767697, 0.54000002145767212)
			r11 = fma(r8, 47.999997019767697, 0.54000002145767212)
			r8 = (r3 + (-0.0099999997764825821))
			r12 = fma(r7, (-0.54000002145767212), 0.54000002145767212)
			r13 = fma(r7, (-0.54000002145767212), 0.54000002145767212)
			r14 = A.ScaleAttr[4]
			r15 = (0.0 - r6)
			r16 = fma(r7, r15, r7)
			r15 = fma(r7, (-0.54000002145767212), 0.54000002145767212)
			r7 = fma(5.5000008381903367, r8, 1.0199999809265137)
			r17 = fma(5.5000008381903367, r8, 1.0199999809265137)
			r18 = fma(5.5000008381903367, r8, 1.0199999809265137)
			r8 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r21 = fma(r9, r16, r12)
			r9 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = (r3 >= 0.029999999329447746)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.029999999329447746))
			r25 = fma(r10, r16, r13)
			r13 = (r3 >= 0.05000000074505806)
			r3 = (r13 and 1.0 or 0.0)
			r13 = (r1 + D[2][4])
			r1 = (0.0 - r24)
			r10 = fma(r6, r1, r6)
			r1 = fma(r11, r16, r15)
			r11 = fma(r23, 3.500002374872397, 1.1299999952316284)
			r15 = fma(r23, 3.500002374872397, 1.1299999952316284)
			r16 = (0.0 - r3)
			r6 = fma(r24, r16, r24)
			r24 = (r13 * r13)
			r16 = fma(r23, 3.500002374872397, 1.1299999952316284)
			r23 = fma(r18, r10, r1)
			r1 = fma(r7, r10, r21)
			r7 = fma(r17, r10, r25)
			r25 = (r24 * 0)
			r24 = fma(r15, r6, r23)
			r23 = fma(r16, r6, r1)
			r1 = fma(r11, r6, r7)
			r6 = (r25 * 0.5)
			r7 = (r6 * 0)
			r6 = (r25 * 0.5)
			r11 = (r6 * (-1))
			r6 = (r25 * 0.5)
			r25 = (r6 * 0)
			r6 = fma(r13, r8, r7)
			r8 = fma(r3, 1.2000000476837158, r23)
			r23 = fma(r13, r19, r11)
			r19 = fma(r3, 1.2000000476837158, r1)
			r1 = fma(r3, 1.2000000476837158, r24)
			r3 = fma(r6, r14, r9)
			r6 = (r4 * r8)
			r8 = fma(r23, r14, r12)
			r23 = (r19 * r2)
			r2 = fma(r13, r20, r25)
			r20 = (r3 * D[4][1])
			K[11] = (r6 * D[3][2])
			r6 = (r1 * r5)
			K[7] = (r23 * D[3][3])
			r23 = fma(r2, r14, r22)
			r22 = (r3 * D[5][1])
			r14 = fma(r8, D[4][2], r20)
			r20 = (r3 * D[6][1])
			K[12] = (r6 * D[3][4])
			r6 = fma(r8, D[5][2], r22)
			r22 = fma(r23, D[4][3], r14)
			r14 = fma(r8, D[6][2], r20)
			r20 = fma(r23, D[5][3], r6)
			K[13] = (r22 + D[4][4])
			r22 = fma(r23, D[6][3], r14)
			K[8] = (r20 + D[5][4])
			r20 = (K[13] * W[11][1])
			r23 = (K[13] * W[10][1])
			K[10] = (r22 + D[6][4])
			r22 = fma(K[8], W[11][2], r20)
			r20 = fma(K[8], W[10][2], r23)
			r23 = fma(K[10], W[11][3], r22)
			r22 = fma(K[10], W[10][3], r20)
			r20 = (r23 + W[11][4])
			r23 = (r22 + W[10][4])
			r22 = fma(0.0, r23, r20)
			r14 = fma(0.0, r20, r23)
			r23 = (1.0 / r22)
			r22 = (r14 * r23)
			r23 = (0.0 - W[18][2])
			r14 = fma(r22, W[18][4], r23)
			r22 = (1.0 / r14)
			r14 = (0.0 - W[18][3])
			r23 = fma(r22, r14, (-2))
			r14 = (r23 * 1)
			r23 = clamp(r14, 0.0, 1.0)
			K[14] = (r23 <= 0.0)
			if (not K[14]) then
			else
				K[9] = (W[18][2] * 5.0)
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
			r6 = (K[11] * r8)
			r8 = (K[7] * r5)
			r5 = (r6 * W[14][1])
			r9 = (r6 * W[13][1])
			r10 = (r6 * W[12][1])
			r6 = (K[12] * r7)
			r7 = fma(r8, W[14][2], r5)
			r5 = fma(r8, W[12][2], r10)
			r10 = fma(r8, W[13][2], r9)
			r8 = fma(r6, W[14][3], r7)
			r7 = fma(r6, W[12][3], r5)
			r5 = fma(r6, W[13][3], r10)
			r6 = (r8 + W[14][4])
			r8 = (r7 + W[12][4])
			r7 = (r5 + W[13][4])
			r5 = (r6 + K[10])
			r6 = (r8 + K[13])
			r8 = (r7 + K[8])
			r7 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r9 = fma(r8, W[9][2], r7)
			r7 = (r6 * W[10][1])
			r11 = fma(r8, W[8][2], r10)
			r10 = fma(r5, W[9][3], r9)
			r9 = (r6 * W[11][1])
			r6 = fma(r8, W[10][2], r7)
			r7 = fma(r5, W[8][3], r11)
			r11 = (r10 + W[9][4])
			r10 = fma(r8, W[11][2], r9)
			r8 = fma(r5, W[10][3], r6)
			r6 = (r7 + W[8][4])
			r7 = fma(r5, W[11][3], r10)
			r10 = (r8 + W[10][4])
			r8 = (r7 + W[11][4])
			r2 = r6
			r4 = r11
			r1 = r10
			r3 = r8
			if (not K[14]) then
			else
				r1 = K[9]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

