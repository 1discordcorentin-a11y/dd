-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__dorm00.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r4 = sqrt(r6)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = sqrt(r9)
			r11 = (r7 > 0.0)
			r12 = (r4 > 0.0)
			r13 = (r10 > 0.0)
			r10 = r4
			r4 = r9
			r14 = r7
			if r11 then
				r7 = rsq(r2)
				r2 = r7
			else
				r2 = 0
			end
			r7 = (r8 + r5)
			r5 = r2
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[23] = r5
			if r13 then
				r8 = rsq(r9)
				r10 = r8
			end
			if r11 then
				r8 = (r5 * D[8][1])
				K[22] = r8
			else
				K[22] = 0
			end
			if r11 then
				r8 = (r5 * D[9][1])
				K[19] = r8
			else
				K[19] = 0
			end
			if r12 then
				r8 = (r6 * D[8][2])
				r9 = r8
			else
				r9 = 0
			end
			K[9] = r9
			if r12 then
				r9 = (r6 * D[9][2])
				r8 = r9
			else
				r8 = 0
			end
			K[10] = r8
			if r11 then
				r11 = (r5 * D[10][1])
				K[23] = r11
			end
			if r12 then
				r11 = (r6 * D[10][2])
				r2 = r11
			end
			K[8] = r2
			if (not r12) then
				K[8] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r13) then
				r4 = 0
			end
			r12 = r4
			if (not r13) then
				r14 = 0
			end
			r4 = r14
			if r13 then
				r14 = (r10 * D[8][3])
				r2 = r14
			else
				r2 = 0
			end
			if r13 then
				r14 = (r10 * D[9][3])
				r4 = r14
			end
			if r13 then
				r13 = (r10 * D[10][3])
				r12 = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.ScaleAttr[4]
			r10 = (r1 + D[2][4])
			r1 = (r3 + 0)
			r14 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r5 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r15 = fma(r1, 47.999997019767697, 0.54000002145767212)
			r16 = fma(r1, 47.999997019767697, 0.54000002145767212)
			r17 = fma(r1, 47.999997019767697, 0.54000002145767212)
			r1 = (r10 * r10)
			r18 = (r1 * 0)
			r1 = (r3 + (-0.0099999997764825821))
			r19 = (r18 * 0.5)
			r20 = (r19 * (-1))
			r19 = (r18 * 0.5)
			r21 = (r19 * 0)
			r19 = (r18 * 0.5)
			r18 = (r19 * 0)
			r19 = fma(r10, r5, r18)
			r5 = fma(r10, r8, r20)
			r8 = fma(r10, r9, r21)
			r10 = fma(r1, 5.5000008381903367, 1.0199999809265137)
			r9 = fma(r1, 5.5000008381903367, 1.0199999809265137)
			r21 = fma(r1, 5.5000008381903367, 1.0199999809265137)
			r1 = fma(r19, r13, r14)
			r14 = fma(r5, r13, r11)
			r5 = fma(r8, r13, r6)
			r13 = (r3 >= 0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = (r1 * D[4][1])
			r6 = (r1 * D[5][1])
			r11 = (r3 >= 0.0099999997764825821)
			r19 = (r11 and 1.0 or 0.0)
			r11 = (r1 * D[6][1])
			r1 = (r3 + (-0.029999999329447746))
			r20 = fma(r14, D[4][2], r13)
			r13 = fma(r14, D[5][2], r6)
			r6 = fma(r8, (-0.54000002145767212), 0.54000002145767212)
			r18 = fma(r8, (-0.54000002145767212), 0.54000002145767212)
			r22 = fma(r8, (-0.54000002145767212), 0.54000002145767212)
			r23 = (0.0 - r19)
			r24 = fma(r8, r23, r8)
			r23 = fma(r5, D[4][3], r20)
			r20 = fma(r14, D[6][2], r11)
			r14 = fma(r5, D[5][3], r13)
			r13 = fma(r1, 3.500002374872397, 1.1299999952316284)
			r11 = fma(r1, 3.500002374872397, 1.1299999952316284)
			r8 = fma(r1, 3.500002374872397, 1.1299999952316284)
			K[12] = (r23 + D[4][4])
			r23 = fma(r16, r24, r18)
			r18 = fma(r5, D[6][3], r20)
			r20 = (r3 >= 0.029999999329447746)
			r5 = (r20 and 1.0 or 0.0)
			K[7] = (r14 + D[5][4])
			r14 = fma(r15, r24, r6)
			r15 = (K[12] * W[10][1])
			r6 = (K[12] * W[11][1])
			r20 = fma(r17, r24, r22)
			r24 = (r3 >= 0.05000000074505806)
			r3 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r5)
			r22 = fma(r19, r24, r19)
			K[17] = (r18 + D[6][4])
			r18 = fma(K[7], W[10][2], r15)
			r15 = A.ScaleAttr[3]
			r24 = fma(K[7], W[11][2], r6)
			r6 = (0.0 - r3)
			r19 = fma(r5, r6, r5)
			r5 = fma(r10, r22, r14)
			r10 = fma(r9, r22, r23)
			r9 = fma(K[17], W[10][3], r18)
			r18 = fma(K[17], W[11][3], r24)
			r24 = fma(r21, r22, r20)
			r22 = fma(r13, r19, r5)
			r13 = A.ScaleAttr[2]
			r5 = (r9 + W[10][4])
			r9 = (r18 + W[11][4])
			r18 = fma(r11, r19, r10)
			r11 = fma(r8, r19, r24)
			r24 = fma(r3, 1.2000000476837158, r22)
			r22 = fma(0.0, r5, r9)
			r8 = fma(0.0, r9, r5)
			r5 = (1.0 / r22)
			r22 = fma(r3, 1.2000000476837158, r11)
			r11 = (r7 * r24)
			r7 = fma(r3, 1.2000000476837158, r18)
			r18 = (r22 * r15)
			K[18] = (r11 * D[3][2])
			K[21] = (r18 * D[3][4])
			r18 = (r8 * r5)
			r8 = (r7 * r13)
			r7 = (0.0 - W[18][2])
			r13 = fma(r18, W[18][4], r7)
			r7 = (1.0 / r13)
			K[16] = (r8 * D[3][3])
			r8 = (0.0 - W[18][3])
			r13 = fma(r7, r8, (-1.5))
			K[14] = (0.0 - r2)
			K[15] = (0.0 - r12)
			r12 = (r13 * 0.66666666666666663)
			r13 = clamp(r12, 0.0, 1.0)
			K[13] = (0.0 - r4)
			K[11] = (r13 <= 0.0)
			if (not K[11]) then
			else
				K[20] = (W[18][2] * 5.0)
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
			r6 = (K[18] * r8)
			r8 = (K[21] * r7)
			r7 = (r6 * K[22])
			r9 = (r6 * K[23])
			r10 = (r6 * K[19])
			r6 = (K[16] * r5)
			r5 = fma(r8, K[9], r7)
			r7 = fma(r8, K[8], r9)
			r9 = fma(r8, K[10], r10)
			r8 = fma(r6, K[14], r5)
			r5 = fma(r6, K[15], r7)
			r7 = fma(r6, K[13], r9)
			r6 = (K[12] + r8)
			r8 = (K[7] + r7)
			r7 = (r6 * W[10][1])
			r9 = (r6 * W[11][1])
			r10 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (K[17] + r5)
			r5 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[11][2], r9)
			r9 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r8 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r10)
			r6 = (r8 + W[10][4])
			r8 = (r5 + W[11][4])
			r5 = (r7 + W[9][4])
			r7 = (r9 + W[8][4])
			r2 = r7
			r4 = r5
			r1 = r6
			r3 = r8
			if (not K[11]) then
			else
				r1 = K[20]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

