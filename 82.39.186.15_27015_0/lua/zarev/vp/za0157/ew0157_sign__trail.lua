-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_sign__trail.lua
local H = ...
local abs = H.abs
local bnot = H.bnot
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
local tobit = H.tobit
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
		r2 = ((K[5] and tobit(-1) or 0))
		if K[5] then
			r4 = W[18][2]
		else
			r4 = 0
		end
		if K[5] then
			r5 = (r4 * 5.0)
			K[4] = f2i(r5)
		end
		if (not K[6]) then
		else
			r5 = A.RandomAttr[1]
			r4 = A.ScaleAttr[1]
			r6 = mn(0.0, r5)
			r7 = (r6 + (-0.0))
			r6 = clamp(r7, 0.0, 1.0)
			r7 = (r6 + r4)
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = A.ScaleAttr[4]
			r6 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = (r5 * 2.0)
			r11 = floor(r10)
			r10 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r13 = (r1 + D[2][4])
			r14 = (r11 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r18 = (r11 > 0.0)
			r11 = (r18 and 1.0 or 0.0)
			r18 = (r10 * 2.0)
			r19 = floor(r18)
			r18 = (r13 * r13)
			r20 = (0.0 - r15)
			r15 = (r20 + r11)
			r20 = (r18 * 2.9999999242136255e-05)
			r18 = (r20 * 0.5)
			r11 = (r18 * 1)
			r18 = (r20 * 0.5)
			r21 = (r18 * 0)
			r18 = (r20 * 0.5)
			r20 = (r18 * 0)
			r18 = fma(r13, r6, r20)
			r6 = fma(r13, r8, r11)
			r8 = fma(r13, r9, r21)
			r13 = (r3 + (-0.10000000149011612))
			r9 = fma(r18, r4, r14)
			r18 = fma(r6, r4, r16)
			r6 = (r3 + (-0.79000002145767212))
			r16 = fma(r13, 0.22246370501057469, 0.80000001192092896)
			r14 = fma(r13, 1.4347825674991539, 0.0099999997764825821)
			r21 = fma(r13, (-1.1123043149604361), 1)
			r13 = (r9 * D[4][1])
			r11 = fma(r8, r4, r17)
			r17 = (r19 < 0.0)
			r8 = (r17 and 1.0 or 0.0)
			r17 = fma(r6, 0.52380964545166842, 1)
			r4 = (r19 > 0.0)
			r19 = (r4 and 1.0 or 0.0)
			r4 = fma(r6, 0.2214287234812522, 0.95349997282028198)
			r20 = fma(r18, D[4][2], r13)
			r13 = fma(r6, (-1.1071905915477767), 0.23251000046730042)
			r6 = (r9 * D[6][1])
			r22 = (r12 * 2.0)
			r23 = floor(r22)
			r22 = fma(r11, D[4][3], r20)
			r20 = fma(r18, D[6][2], r6)
			r6 = (r5 + r12)
			r24 = (r10 + r12)
			K[23] = (r22 + D[4][4])
			r22 = (0.0 - r8)
			r8 = (r22 + r19)
			r22 = fma(r11, D[6][3], r20)
			r20 = (r5 + r10)
			r19 = fma(r6, 0.5, (-0.5))
			r6 = fma(r24, 0.5, (-0.5))
			r24 = (0.0 - K[23])
			r25 = (r24 + W[17][1])
			r24 = (r23 < 0.0)
			r26 = (r24 and 1.0 or 0.0)
			K[24] = (r22 + D[6][4])
			r22 = fma(r20, 0.5, (-0.5))
			r20 = (r19 * 0)
			r19 = (r23 > 0.0)
			r23 = (r19 and 1.0 or 0.0)
			r19 = abs(r25)
			r24 = (r19 == 0.0)
			r19 = (0.0 - K[24])
			r27 = (r19 + W[17][3])
			r19 = (0.0 - r26)
			r26 = (r19 + r23)
			r23 = (r3 >= 0.10000000149011612)
			r19 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.79000002145767212)
			r28 = (r23 and 1.0 or 0.0)
			r23 = (r22 * 0)
			r22 = (r6 * 0)
			r6 = fma(r20, 2.0, 0)
			r20 = abs(r27)
			r29 = (r20 == 0.0)
			r20 = (r29 and r24)
			r29 = (r15 * 0)
			r15 = fma(r19, (-0.80000001192092896), 0.80000001192092896)
			r30 = fma(r19, (-0.0099999997764825821), 0.0099999997764825821)
			r31 = fma(r19, (-1), 1)
			r32 = (0.0 - r28)
			r33 = fma(r19, r32, r19)
			r19 = fma(r23, 2.0, 0)
			r23 = fma(r22, 2.0, 0)
			r22 = (r8 * 0)
			r8 = (r26 * 0)
			r26 = A.ScaleAttr[2]
			r32 = (r6 * r29)
			r29 = r15
			r34 = f2i(r19)
			r35 = fma(r16, r33, r15)
			r15 = f2i(r1)
			if r20 then
				r16 = (0.0 - K[24])
				r36 = (0.0 - W[17][3])
				r37 = (r16 < r36)
				r2 = ((r37 and tobit(-1) or 0))
			end
			r37 = (r19 * r22)
			r22 = (r23 * r8)
			r8 = A.ScaleAttr[3]
			r36 = fma(r14, r33, r30)
			r14 = (0.0 - K[23])
			r30 = (0.0 - W[17][1])
			r16 = (r14 > r30)
			r30 = (r16 and r20)
			r16 = fma(r32, (-2.0), r6)
			r6 = fma(r21, r33, r31)
			r21 = (r5 + (-0.5))
			r5 = (r10 + (-0.5))
			r10 = fma(r37, (-2.0), r19)
			r37 = (r12 + (-0.5))
			r12 = fma(r22, (-2.0), r23)
			r22 = abs(r27)
			r23 = (r22 == 0.0)
			r22 = (((r23 and tobit(-1) or 0)) == 0)
			r19 = (((r23 and tobit(-1) or 0)) < 0)
			r23 = (r21 * 0)
			r21 = ((r30 and tobit(-1) or 0))
			r33 = r12
			if r20 then
				r31 = bnot(r2)
				r2 = (((r31 ~= 0)) and 0.0 or 3.1415927410125732)
				r29 = r2
			end
			r2 = (r5 * 0)
			r5 = (r3 >= 1)
			r3 = (r5 and 1.0 or 0.0)
			r5 = (r37 * 0)
			r37 = fma(r10, r1, r23)
			r10 = f2i(r29)
			if r20 then
				r23 = (0.0 - r29)
				r29 = (r23 + (-0.0))
				r34 = f2i(r29)
			end
			r29 = fma(r12, r1, r2)
			r12 = (0.0 - r3)
			r2 = fma(r28, r12, r28)
			r12 = fma(r16, r1, r5)
			if r30 then
				r10 = r34
			end
			r34 = fma(r4, r2, r35)
			r35 = fma(r17, r2, r36)
			if r20 then
				r15 = r10
			end
			r10 = (not r22)
			r22 = (r19 or r10)
			r19 = (r24 and r22)
			r22 = r15
			r24 = i2f(r15)
			if (not r19) then
				r19 = abs(r25)
				r15 = (r19 == i2f(2139095040))
				r19 = abs(r27)
				r10 = (r19 == i2f(2139095040))
				r19 = (((r10 and tobit(-1) or 0)) == 0)
				r20 = (((r10 and tobit(-1) or 0)) < 0)
				r10 = abs(r27)
				r36 = (r10 == i2f(2139095040))
				r10 = (r36 and r15)
				if r10 then
					r36 = (0.0 - K[24])
					r17 = (0.0 - W[17][3])
					r4 = (r36 < r17)
					r21 = ((r4 and tobit(-1) or 0))
				end
				if r10 then
					r22 = 1061752795
				end
				r4 = (0.0 - K[23])
				r36 = (0.0 - W[17][1])
				r17 = (r4 > r36)
				r36 = (r17 and r10)
				r17 = i2f(r22)
				if r10 then
					r4 = bnot(r21)
					r21 = (((r4 ~= 0)) and i2f(r22) or 2.356194496154785)
					r17 = r21
				end
				r21 = r17
				if r10 then
					r10 = (0.0 - r17)
					r17 = (r10 + (-0.0))
					r33 = r17
				end
				if r36 then
					r21 = r33
				end
				r33 = (not r19)
				r19 = (r20 or r33)
				r20 = (r15 and r19)
				r24 = r21
				if (not r20) then
					r20 = abs(r25)
					r21 = abs(r27)
					r15 = mx(r20, r21)
					r20 = abs(r25)
					r21 = abs(r27)
					r19 = mn(r20, r21)
					r20 = (0.0 - K[24])
					r21 = (0.0 - W[17][3])
					r33 = (r20 < r21)
					r20 = (r15 >= 16.0)
					r21 = r15
					r36 = r19
					if r20 then
						r17 = (r15 * 0.0625)
						r21 = r17
					end
					if r20 then
						r20 = (r19 * 0.0625)
						r36 = r20
					end
					r20 = (1.0 / r21)
					r21 = abs(r25)
					r19 = abs(r27)
					r17 = (r21 > r19)
					r21 = (r20 * r36)
					r20 = (r21 * r21)
					r36 = (r20 + 11.3353882)
					r19 = fma(r20, (-0.8233629465103149), (-5.67486715))
					r15 = fma(r20, r36, 28.84246826171875)
					r36 = fma(r20, r19, (-6.565555095672607))
					r19 = fma(r20, r15, 19.696670532226562)
					r15 = (r20 * r36)
					r20 = (1.0 / r19)
					r19 = (r21 * r15)
					r15 = fma(r19, r20, r21)
					r19 = r15
					if r17 then
						r17 = (0.0 - r15)
						r15 = (r17 + 1.57079637)
						r19 = r15
					end
					r15 = (0.0 - K[23])
					r17 = (0.0 - W[17][1])
					r20 = (r15 > r17)
					r17 = r19
					if r33 then
						r33 = (0.0 - r19)
						r19 = (r33 + 3.14159274)
						r17 = r19
					end
					r24 = r17
					if r20 then
						r20 = (0.0 - r17)
						r17 = (r20 + (-0.0))
						r24 = r17
					end
				end
			end
			r17 = (0.0 - r24)
			r24 = (r29 + r17)
			r29 = fma(r13, r2, r6)
			r2 = cos(r37)
			r13 = sin(r37)
			r37 = cos(r12)
			r6 = (r9 * D[5][1])
			r9 = sin(r24)
			r17 = fma(r3, 1, r34)
			r34 = cos(r24)
			r24 = fma(r3, 1.1100000143051147, r35)
			r35 = fma(r3, 0, r29)
			K[19] = sin(r12)
			r12 = fma(r18, D[5][2], r6)
			r18 = (r7 * r17)
			r17 = (r24 * r26)
			r26 = (r35 * r8)
			K[7] = (r2 * r37)
			K[8] = (r13 * r37)
			r35 = fma(r11, D[5][3], r12)
			r12 = (r9 * r2)
			r11 = (r34 * r2)
			r2 = (r13 * r9)
			r8 = (r13 * r34)
			K[11] = (r34 * r37)
			K[10] = (r9 * r37)
			K[9] = (r18 * D[3][2])
			K[14] = (r17 * D[3][3])
			K[13] = fma(K[19], r11, r2)
			r17 = (0.0 - r12)
			K[12] = fma(K[19], r8, r17)
			r17 = (0.0 - r8)
			K[17] = fma(K[19], r12, r17)
			K[16] = fma(K[19], r2, r11)
			K[15] = (r26 * D[3][4])
			K[18] = (r35 + D[5][4])
			r35 = (0.0 - K[18])
			r26 = (r35 + W[17][2])
			r35 = (r25 * r25)
			r2 = fma(r26, r26, r35)
			r35 = fma(r27, r27, r2)
			r2 = rsq(r35)
			r35 = (r2 * r25)
			r25 = (r26 * r2)
			r26 = (r2 * r27)
			K[21] = (r35 * (-0.10000000149011612))
			K[20] = (r25 * (-0.10000000149011612))
			K[22] = (r26 * (-0.10000000149011612))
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.10000000149011612), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r7)
			r7 = (K[14] * r8)
			r8 = (K[9] * r6)
			r6 = (0.0 - r7)
			r9 = (K[19] * r6)
			r6 = (K[7] * r7)
			r10 = (K[8] * r7)
			r7 = fma(K[11], r8, r9)
			r9 = fma(K[13], r8, r6)
			r6 = fma(K[12], r8, r10)
			r8 = fma(K[10], r5, r7)
			r7 = fma(K[17], r5, r9)
			r9 = fma(K[16], r5, r6)
			r6 = (K[23] + r8)
			r8 = (K[18] + r7)
			r7 = (K[24] + r9)
			r9 = (r6 + K[21])
			r6 = (r8 + K[20])
			r8 = (r7 + K[22])
			r7 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r10 = (r9 * W[8][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r6, W[11][2], r7)
			r7 = fma(r6, W[10][2], r5)
			r5 = fma(r6, W[8][2], r10)
			r10 = fma(r6, W[9][2], r11)
			r11 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[9][3], r10)
			r8 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r7 + W[8][4])
			r7 = (r5 + W[9][4])
			r2 = r9
			r4 = r7
			r1 = r11
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

