-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__trail.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r4 = A.RandomAttr[2]
			r6 = A.ScaleAttr[4]
			r8 = (r5 * 2.0)
			r9 = A.RandomAttr[3]
			r10 = floor(r8)
			r8 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r13 = (r1 + D[2][4])
			r14 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = (r13 * r13)
			r18 = (r10 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r10 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (r4 * 2.0)
			r20 = floor(r18)
			r18 = (r17 * 2.9999999242136255e-05)
			r17 = (0.0 - r19)
			r19 = (r17 + r10)
			r10 = (r18 * 0.5)
			r17 = (r10 * 1)
			r10 = (r18 * 0.5)
			r21 = (r10 * 0)
			r10 = (r18 * 0.5)
			r18 = (r10 * 0)
			r10 = fma(r13, r8, r18)
			r8 = (r9 * 2.0)
			r18 = fma(r13, r11, r17)
			r17 = fma(r13, r12, r21)
			r13 = floor(r8)
			r8 = (r3 + (-0.10000000149011612))
			r12 = fma(r10, r6, r14)
			r14 = fma(r18, r6, r15)
			r18 = (r20 < 0.0)
			r15 = (r18 and 1.0 or 0.0)
			r18 = fma(r8, 0.22246370501057469, 0.80000001192092896)
			r10 = (r20 > 0.0)
			r20 = (r10 and 1.0 or 0.0)
			r10 = fma(r8, 1.4347825674991539, 0.0099999997764825821)
			r21 = (r12 * D[4][1])
			r11 = fma(r8, (-1.1123043149604361), 1)
			r8 = fma(r17, r6, r16)
			r6 = (r3 + (-0.79000002145767212))
			r16 = (r13 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r15)
			r15 = (r16 + r20)
			r16 = (r13 > 0.0)
			r13 = (r16 and 1.0 or 0.0)
			r16 = fma(r14, D[4][2], r21)
			r21 = fma(r6, 0.2214287234812522, 0.95349997282028198)
			r20 = (r4 + r9)
			r22 = (0.0 - r17)
			r17 = (r22 + r13)
			r22 = fma(r8, D[4][3], r16)
			r16 = (r12 * D[6][1])
			r13 = (r5 + r9)
			r23 = fma(r6, 0.52380964545166842, 1)
			K[23] = (r22 + D[4][4])
			r22 = fma(r14, D[6][2], r16)
			r16 = fma(r6, (-1.1071905915477767), 0.23251000046730042)
			r6 = (r3 >= 0.10000000149011612)
			r24 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - K[23])
			r25 = (r6 + W[17][1])
			r6 = fma(r8, D[6][3], r22)
			r22 = (r5 + r4)
			r26 = (r3 >= 0.79000002145767212)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r20, 0.5, (-0.5))
			r20 = abs(r25)
			r28 = (r20 == 0.0)
			K[20] = (r6 + D[6][4])
			r6 = fma(r22, 0.5, (-0.5))
			r22 = fma(r13, 0.5, (-0.5))
			r13 = fma(r24, (-0.80000001192092896), 0.80000001192092896)
			r20 = f2i(r13)
			r29 = (0.0 - K[20])
			r30 = (r29 + W[17][3])
			r29 = fma(r24, (-0.0099999997764825821), 0.0099999997764825821)
			r31 = fma(r24, (-1), 1)
			r32 = (0.0 - r27)
			r33 = fma(r24, r32, r24)
			r32 = abs(r30)
			r24 = (r32 == 0.0)
			r32 = (r24 and r28)
			r24 = (r26 * 0)
			r26 = (r22 * 0)
			r22 = (r19 * 0)
			r19 = fma(r10, r33, r29)
			r10 = (r17 * 0)
			r17 = A.ScaleAttr[2]
			r29 = (r6 * 0)
			r6 = fma(r24, 2.0, 0)
			r24 = fma(r26, 2.0, 0)
			r26 = (r15 * 0)
			r15 = r33
			r34 = r19
			r35 = fma(r29, 2.0, 0)
			r29 = (r6 * r10)
			r10 = f2i(r1)
			if r32 then
				r36 = (0.0 - K[20])
				r37 = (0.0 - W[17][3])
				r38 = (r36 < r37)
				r2 = ((r38 and tobit(-1) or 0))
			end
			r38 = fma(r18, r33, r13)
			r18 = fma(r11, r33, r31)
			r33 = (r24 * r22)
			r22 = A.ScaleAttr[3]
			r31 = (0.0 - K[23])
			r11 = (0.0 - W[17][1])
			r13 = (r31 > r11)
			r11 = (r13 and r32)
			r13 = fma(r29, (-2.0), r6)
			r6 = (r35 * r26)
			r26 = (r5 + (-0.5))
			r5 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = abs(r30)
			r29 = (r9 == 0.0)
			r9 = (((r29 and tobit(-1) or 0)) == 0)
			r31 = (((r29 and tobit(-1) or 0)) < 0)
			r29 = fma(r33, (-2.0), r24)
			r33 = (r3 >= 1)
			r3 = (r33 and 1.0 or 0.0)
			r33 = fma(r6, (-2.0), r35)
			r35 = ((r11 and tobit(-1) or 0))
			if r32 then
				r6 = bnot(r2)
				r2 = (((r6 ~= 0)) and 0.0 or 3.1415927410125732)
				r15 = r2
			end
			r2 = (r26 * 0)
			r26 = (r5 * 0)
			r5 = (r4 * 0)
			r4 = (0.0 - r3)
			r6 = fma(r27, r4, r27)
			r27 = f2i(r15)
			if r32 then
				r4 = (0.0 - r15)
				r15 = (r4 + (-0.0))
				r20 = f2i(r15)
			end
			r15 = fma(r33, r1, r2)
			r33 = fma(r13, r1, r26)
			r26 = fma(r29, r1, r5)
			r29 = fma(r21, r6, r38)
			r21 = fma(r23, r6, r19)
			if r11 then
				r27 = r20
			end
			if r32 then
				r10 = r27
			end
			r27 = (not r9)
			r9 = (r31 or r27)
			r31 = (r28 and r9)
			r9 = r10
			r28 = i2f(r10)
			if (not r31) then
				r31 = abs(r25)
				r10 = (r31 == i2f(2139095040))
				r31 = abs(r30)
				r27 = (r31 == i2f(2139095040))
				r31 = (((r27 and tobit(-1) or 0)) == 0)
				r32 = (((r27 and tobit(-1) or 0)) < 0)
				r27 = abs(r30)
				r20 = (r27 == i2f(2139095040))
				r27 = (r20 and r10)
				if r27 then
					r20 = (0.0 - K[20])
					r11 = (0.0 - W[17][3])
					r23 = (r20 < r11)
					r35 = ((r23 and tobit(-1) or 0))
				end
				if r27 then
					r9 = 1061752795
				end
				r23 = (0.0 - K[23])
				r20 = (0.0 - W[17][1])
				r11 = (r23 > r20)
				r20 = (r11 and r27)
				r11 = i2f(r9)
				if r27 then
					r23 = bnot(r35)
					r35 = (((r23 ~= 0)) and i2f(r9) or 2.356194496154785)
					r11 = r35
				end
				r35 = r11
				if r27 then
					r27 = (0.0 - r11)
					r11 = (r27 + (-0.0))
					r34 = r11
				end
				if r20 then
					r35 = r34
				end
				r34 = (not r31)
				r31 = (r32 or r34)
				r34 = (r10 and r31)
				r28 = r35
				if (not r34) then
					r34 = abs(r25)
					r35 = abs(r30)
					r10 = mx(r34, r35)
					r34 = abs(r25)
					r35 = abs(r30)
					r31 = mn(r34, r35)
					r34 = (0.0 - K[20])
					r35 = (0.0 - W[17][3])
					r32 = (r34 < r35)
					r34 = (r10 >= 16.0)
					r35 = r10
					r20 = r31
					if r34 then
						r11 = (r10 * 0.0625)
						r35 = r11
					end
					if r34 then
						r34 = (r31 * 0.0625)
						r20 = r34
					end
					r34 = (1.0 / r35)
					r35 = abs(r25)
					r31 = abs(r30)
					r11 = (r35 > r31)
					r35 = (r34 * r20)
					r34 = (r35 * r35)
					r20 = (r34 + 11.3353882)
					r31 = fma(r34, (-0.8233629465103149), (-5.67486715))
					r10 = fma(r34, r20, 28.84246826171875)
					r20 = fma(r34, r31, (-6.565555095672607))
					r31 = fma(r34, r10, 19.696670532226562)
					r10 = (r34 * r20)
					r34 = (1.0 / r31)
					r31 = (r35 * r10)
					r10 = fma(r31, r34, r35)
					r34 = r10
					if r11 then
						r11 = (0.0 - r10)
						r10 = (r11 + 1.57079637)
						r34 = r10
					end
					r10 = (0.0 - K[23])
					r11 = (0.0 - W[17][1])
					r31 = (r10 > r11)
					r11 = r34
					if r32 then
						r32 = (0.0 - r34)
						r34 = (r32 + 3.14159274)
						r11 = r34
					end
					r28 = r11
					if r31 then
						r31 = (0.0 - r11)
						r11 = (r31 + (-0.0))
						r28 = r11
					end
				end
			end
			r11 = (0.0 - r28)
			r28 = (r33 + r11)
			r33 = fma(r16, r6, r18)
			r16 = (r12 * D[5][1])
			r12 = cos(r15)
			r6 = sin(r15)
			r15 = fma(r3, 0, r33)
			r33 = cos(r26)
			r18 = fma(r3, 1, r29)
			r29 = sin(r28)
			r11 = fma(r14, D[5][2], r16)
			r14 = cos(r28)
			K[17] = sin(r26)
			r26 = fma(r3, 1.1100000143051147, r21)
			r3 = (r15 * r22)
			r22 = (r7 * r18)
			r18 = fma(r8, D[5][3], r11)
			r11 = (r26 * r17)
			K[7] = (r12 * r33)
			K[21] = (r6 * r33)
			K[22] = (r3 * D[3][4])
			r3 = (r29 * r12)
			r17 = (r14 * r12)
			r12 = (r6 * r29)
			r26 = (r6 * r14)
			K[9] = (r14 * r33)
			K[8] = (r29 * r33)
			K[12] = (r22 * D[3][2])
			K[11] = (r11 * D[3][3])
			K[10] = fma(K[17], r17, r12)
			r11 = (0.0 - r3)
			K[15] = fma(K[17], r26, r11)
			r11 = (0.0 - r26)
			K[14] = fma(K[17], r3, r11)
			K[13] = fma(K[17], r12, r17)
			K[16] = (r18 + D[5][4])
			r18 = (0.0 - K[16])
			r17 = (r18 + W[17][2])
			r18 = (r25 * r25)
			r12 = fma(r17, r17, r18)
			r18 = fma(r30, r30, r12)
			r12 = rsq(r18)
			r18 = (r12 * r25)
			r25 = (r17 * r12)
			r17 = (r12 * r30)
			K[19] = (r18 * (-0.10000000149011612))
			K[18] = (r25 * (-0.10000000149011612))
			K[24] = (r17 * (-0.10000000149011612))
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
			r8 = fma(0.5, (-0.10000000149011612), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[22] * r7)
			r7 = (K[11] * r8)
			r8 = (K[12] * r6)
			r6 = (0.0 - r7)
			r9 = (K[17] * r6)
			r6 = (K[7] * r7)
			r10 = (K[21] * r7)
			r7 = fma(K[9], r8, r9)
			r9 = fma(K[10], r8, r6)
			r6 = fma(K[15], r8, r10)
			r10 = fma(K[8], r5, r7)
			r7 = fma(K[14], r5, r9)
			r9 = fma(K[13], r5, r6)
			r5 = (K[23] + r10)
			r10 = (K[16] + r7)
			r7 = (K[20] + r9)
			r9 = (r5 + K[19])
			r5 = (r10 + K[18])
			r10 = (r7 + K[24])
			r7 = (r9 * W[11][1])
			r6 = (r9 * W[10][1])
			r8 = (r9 * W[8][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r5, W[11][2], r7)
			r7 = fma(r5, W[10][2], r6)
			r6 = fma(r5, W[8][2], r8)
			r8 = fma(r5, W[9][2], r11)
			r11 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[8][3], r6)
			r6 = fma(r10, W[9][3], r8)
			r10 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r7 + W[8][4])
			r7 = (r6 + W[9][4])
			r2 = r9
			r4 = r7
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

